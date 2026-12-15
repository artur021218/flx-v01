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
 * Adapter Speechace — Pronunciation & Fluency Assessment (text + audio).
 *
 * HTTP: POST https://api.speechace.co/api/scoring/text/v9/json
 *   query : key={SPEECHACE_API_KEY}&dialect=en-us|en-gb
 *   form  : text (reference), user_audio_file (WAV)
 *
 * Resposta normalizada: score geral pronúncia, fluency (plano Pro), score por
 * palavra; sílabas/fonemas quando a resposta contiver dados de phones.
 * Nenhuma revisão de gramática é feita aqui — apenas leitura guiada.
 */
@Injectable()
export class SpeechacePronunciationEngine extends BasePronunciationEngine {
  readonly id = 'speechace' as const;
  readonly engineVersion: string | null = 'v9-json';

  private get apiKey(): string {
    return process.env.SPEECHACE_API_KEY ?? '';
  }

  isConfigured(): boolean {
    return this.apiKey.trim().length > 0;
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
        'Speechace não configurada: defina SPEECHACE_API_KEY no ambiente.',
      );
    }

    const dialect = input.variant.toLowerCase(); // en-us | en-gb
    const url =
      `https://api.speechace.co/api/scoring/text/v9/json` +
      `?key=${encodeURIComponent(this.apiKey)}` +
      `&dialect=${encodeURIComponent(dialect)}`;

    const form = new FormData();
    form.append('text', input.referenceText);
    form.append(
      'user_audio_file',
      new Blob([new Uint8Array(input.audio)], { type: input.mimeType }),
      input.filename,
    );

    const startedAt = Date.now();

    let status: number;
    let bodyText: string;
    try {
      const response = await fetch(url, { method: 'POST', body: form });
      status = response.status;
      bodyText = await response.text();
    } catch (error) {
      throw new ServiceUnavailableException(
        `Speechace inacessível: ${(error as Error).message}`,
      );
    }

    const latencyMs = Date.now() - startedAt;

    if (status < 200 || status >= 300) {
      throw new ServiceUnavailableException(
        `Speechace respondeu HTTP ${status} (verifique key/dialect/formato de áudio).`,
      );
    }

    let raw: unknown;
    try {
      raw = JSON.parse(bodyText);
    } catch {
      throw new ServiceUnavailableException(
        'Speechace retornou resposta não-JSON.',
      );
    }

    const sentence = (raw as any)?.text_score?.sentence_score_list?.[0];
    const textScore = (raw as any)?.text_score ?? {};

    const pronunciationScore = toNullableNumber(
      sentence?.overall_pronunciation_score ??
        textScore.overall_pronunciation_score ??
        textScore.total_pronunciation_score,
    );

    const overallScore = pronunciationScore;

    const fluencyScore = toNullableNumber(sentence?.fluency_score);

    const wordResults: PronunciationWordResult[] = this.extractWords(
      sentence,
      textScore,
    );
    const phonemeResults: PronunciationPhonemeResult[] = this.extractPhonemes(
      wordResults,
      sentence,
      textScore,
    );

    return this.buildResult({
      referenceText: input.referenceText,
      language: input.language,
      variant: input.variant,
      latencyMs,
      overallScore,
      pronunciationScore,
      fluencyScore,
      completenessScore: null,
      wordResults,
      phonemeResults,
      rawResponse: raw,
    });
  }

  private extractWords(
    sentence: any | undefined,
    textScore: any,
  ): PronunciationWordResult[] {
    const list: any[] =
      sentence?.word_score_list ?? textScore.word_score_list ?? [];
    const words: PronunciationWordResult[] = [];
    for (const item of list) {
      const label = item?.word ?? item?.text;
      if (typeof label !== 'string') continue;
      words.push({
        word: label,
        score: toNullableNumber(item?.pronunciation_score),
        errorType:
          typeof item?.error_type === 'string' ? item.error_type : null,
      });
    }
    return words;
  }

  /** Speechace v9 expõe sílabas (e phone scores quando presente na resposta). */
  private extractPhonemes(
    words: PronunciationWordResult[],
    sentence: any | undefined,
    textScore: any,
  ): PronunciationPhonemeResult[] {
    const phonemes: PronunciationPhonemeResult[] = [];

    const rawWords: any[] =
      sentence?.word_score_list ?? textScore.word_score_list ?? [];

    rawWords.forEach((item, index) => {
      const word = words[index]?.word;
      const syllableList: any[] = item?.syllable_score_list ?? [];
      for (const syllable of syllableList) {
        const phones: any[] =
          syllable?.phones ?? syllable?.phone_score_list ?? [];
        for (const phone of phones) {
          const label = phone?.phoneme ?? phone?.phone;
          if (typeof label !== 'string') continue;
          phonemes.push({
            phoneme: label,
            score: toNullableNumber(phone?.pronunciation_score ?? phone?.score),
            errorType:
              typeof phone?.error_type === 'string' ? phone.error_type : null,
            word,
          });
        }
      }
    });

    return phonemes;
  }
}
