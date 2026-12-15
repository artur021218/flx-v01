import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import {
  BasePronunciationEngine,
  toNullableNumber,
} from './base.pronunciation-engine';
import {
  PronunciationPhonemeResult,
  PronunciationPocResult,
  PronunciationWordResult,
} from './pronunciation-engine.interface';

/**
 * Adapter Azure Speech — Pronunciation Assessment via REST (sem SDK).
 *
 * HTTP: POST https://{region}.stt.speech.microsoft.com/speech/recognition/conversation/cognitiveservices/v1
 *   headers: Ocp-Apim-Subscription-Key, Content-Type audio/wav; codecs=audio/pcm; samplerate=16000,
 *            Pronunciation-Assessment (base64 JSON com referenceText, granularity=Phoneme,
 *            dimension=Comprehensive, enableMiscue=true)
 *   body   : bytes do WAV (PCM16 16kHz mono — formato já produzido pelo recorder do FlyLang)
 *
 * A REST permite pronúncia/fl uência/completude, palavras e fonemas com errorType
 * (Omission, Insertion, Mispronunciation, None). Áudio limitado a 30s para
 * pronúncia assessment (limite do serviço).
 */
@Injectable()
export class AzurePronunciationEngine extends BasePronunciationEngine {
  readonly id = 'azure' as const;
  readonly engineVersion: string | null = 'v1-rest (Pron-Assessment header)';

  private get region(): string {
    return process.env.AZURE_SPEECH_REGION ?? '';
  }

  private get key(): string {
    return process.env.AZURE_SPEECH_KEY ?? '';
  }

  isConfigured(): boolean {
    return this.region.trim().length > 0 && this.key.trim().length > 0;
  }

  async assess(input: {
    audio: Buffer;
    mimeType: string;
    filename: string;
    referenceText: string;
    language: string;
    variant: string;
  }): Promise<PronunciationPocResult> {
    if (!this.isConfigured()) {
      throw new ServiceUnavailableException(
        'Azure não configurada: defina AZURE_SPEECH_KEY e AZURE_SPEECH_REGION no ambiente.',
      );
    }

    const url =
      `https://${this.region}.stt.speech.microsoft.com` +
      `/speech/recognition/conversation/cognitiveservices/v1` +
      `?language=${encodeURIComponent(input.variant)}&format=detailed`;

    const pronunciationParams = JSON.stringify({
      pronunciationAssessmentEnabled: true,
      referenceText: input.referenceText,
      granularity: 'Phoneme',
      dimension: 'Comprehensive',
      enableMiscue: true,
      contentType: 'audio/wav',
      scenario: 'Assessment',
    });
    const base64Params = Buffer.from(pronunciationParams).toString('base64');

    const startedAt = Date.now();

    let status: number;
    let bodyText: string;
    try {
      const response = await fetch(url, {
        method: 'POST',
        headers: {
          'Ocp-Apim-Subscription-Key': this.key,
          'Content-Type': 'audio/wav; codecs=audio/pcm; samplerate=16000',
          'Pronunciation-Assessment': base64Params,
        },
        body: new Uint8Array(input.audio),
      });
      status = response.status;
      bodyText = await response.text();
    } catch (error) {
      throw new ServiceUnavailableException(
        `Azure inacessível: ${(error as Error).message}`,
      );
    }

    const latencyMs = Date.now() - startedAt;

    if (status < 200 || status >= 300) {
      throw new ServiceUnavailableException(
        `Azure respondeu HTTP ${status} (verifique chave/região/áudio).`,
      );
    }

    let raw: unknown;
    try {
      raw = JSON.parse(bodyText);
    } catch {
      throw new ServiceUnavailableException(
        'Azure retornou resposta não-JSON.',
      );
    }

    const top = (raw as any)?.NBest?.[0] ?? null;
    const pa = top?.PronunciationAssessment ?? null;

    // REST short-audio devolve campos ACHATADOS no NBest[0]
    // (PronScore/AccuracyScore/FluencyScore/CompletenessScore) e nos Words
    // (AccuracyScore/ErrorType) e em Phonemes[].AccuracyScore — diferente do
    // formato SDK (WebSocket) que aninha tudo em PronunciationAssessment.
    // Lemos ambos com prioridade REST (observado ao vivo em 2026-08-31).
    const pronunciationScore =
      toNullableNumber(pa?.Accuracy) ?? toNullableNumber(top?.AccuracyScore);
    const overallScore =
      toNullableNumber(pa?.PronScore) ??
      toNullableNumber(top?.PronScore) ??
      pronunciationScore;
    const fluencyScore =
      toNullableNumber(pa?.Fluency) ?? toNullableNumber(top?.FluencyScore);
    const completenessScore =
      toNullableNumber(pa?.Completeness) ??
      toNullableNumber(top?.CompletenessScore);

    const wordResults: PronunciationWordResult[] = this.extractWords(top);
    const phonemeResults: PronunciationPhonemeResult[] =
      this.extractPhonemes(top);

    return this.buildResult({
      referenceText: input.referenceText,
      language: input.language,
      variant: input.variant,
      latencyMs,
      overallScore,
      pronunciationScore,
      fluencyScore,
      completenessScore,
      wordResults,
      phonemeResults,
      rawResponse: raw,
    });
  }

  private extractWords(top: any | null): PronunciationWordResult[] {
    const words: PronunciationWordResult[] = [];
    if (!top?.Words || !Array.isArray(top.Words)) return words;

    for (const item of top.Words) {
      const label = item?.Word ?? item?.Lexical;
      if (typeof label !== 'string') continue;
      const wordPa = item?.PronunciationAssessment ?? null;
      words.push({
        word: label,
        score:
          toNullableNumber(wordPa?.Accuracy) ??
          toNullableNumber(item?.AccuracyScore),
        errorType:
          typeof wordPa?.ErrorType === 'string'
            ? wordPa.ErrorType
            : typeof item?.ErrorType === 'string'
              ? item.ErrorType
              : null,
      });
    }

    return words;
  }

  private extractPhonemes(top: any | null): PronunciationPhonemeResult[] {
    const phonemes: PronunciationPhonemeResult[] = [];
    if (!top?.Words || !Array.isArray(top.Words)) return phonemes;

    for (const item of top.Words) {
      const word = item?.Word ?? item?.Lexical;
      const phones: any[] = item?.Phonemes ?? [];
      for (const phone of phones) {
        const label = phone?.Phoneme;
        if (typeof label !== 'string') continue;
        const wordPa = phone?.PronunciationAssessment ?? phone;
        phonemes.push({
          phoneme: label,
          score:
            toNullableNumber(wordPa?.Accuracy) ??
            toNullableNumber(phone?.AccuracyScore),
          errorType:
            typeof wordPa?.ErrorType === 'string'
              ? wordPa.ErrorType
              : typeof phone?.ErrorType === 'string'
                ? phone.ErrorType
                : null,
          word: typeof word === 'string' ? word : null,
        });
      }
    }

    return phonemes;
  }
}
