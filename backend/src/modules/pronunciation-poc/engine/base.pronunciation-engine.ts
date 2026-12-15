import {
  PronunciationEngine,
  PronunciationPhonemeResult,
  PronunciationPocResult,
  PronunciationWordResult,
} from './pronunciation-engine.interface';

/**
 * Adapter base comum: constrói o resultado normalizado a partir da resposta
 * bruta. Sempre tolerante — campos ausentes viram null (nunca 0 inventado).
 */
export abstract class BasePronunciationEngine implements PronunciationEngine {
  abstract readonly id: 'speechace' | 'azure';
  abstract readonly engineVersion: string | null;
  abstract isConfigured(): boolean;

  abstract assess(input: {
    audio: Buffer;
    mimeType: string;
    filename: string;
    referenceText: string;
    language: string;
    variant: string;
  }): Promise<PronunciationPocResult>;

  protected buildResult(input: {
    referenceText: string;
    language: string;
    variant: string;
    latencyMs: number;
    overallScore: number | null;
    pronunciationScore: number | null;
    fluencyScore: number | null;
    completenessScore: number | null;
    wordResults: PronunciationWordResult[];
    phonemeResults: PronunciationPhonemeResult[];
    rawResponse: unknown;
  }): PronunciationPocResult {
    return {
      engine: this.id,
      engineVersion: this.engineVersion,
      referenceText: input.referenceText,
      language: input.language,
      variant: input.variant,
      overallScore: input.overallScore,
      pronunciationScore: input.pronunciationScore,
      fluencyScore: input.fluencyScore,
      completenessScore: input.completenessScore,
      wordResults: input.wordResults,
      phonemeResults: input.phonemeResults,
      errors: this.buildErrors(input.wordResults, input.phonemeResults),
      latencyMs: input.latencyMs,
      rawResponse: input.rawResponse,
    };
  }

  /** Erros derivados APENAS de informações explícitas da engine (errorType). */
  private buildErrors(
    words: PronunciationWordResult[],
    phonemes: PronunciationPhonemeResult[],
  ): PronunciationPocResult['errors'] {
    const errors: PronunciationPocResult['errors'] = [];

    for (const word of words) {
      if (
        word.errorType &&
        word.errorType !== 'None' &&
        word.errorType !== 'none'
      ) {
        errors.push({
          errorType: word.errorType,
          word: word.word,
          phoneme: null,
          message: null,
        });
      }
    }

    for (const phoneme of phonemes) {
      if (
        phoneme.errorType &&
        phoneme.errorType !== 'None' &&
        phoneme.errorType !== 'none'
      ) {
        errors.push({
          errorType: phoneme.errorType,
          word: phoneme.word,
          phoneme: phoneme.phoneme,
          message: null,
        });
      }
    }

    return errors;
  }
}

/** Converte número com segurança (string/float NaN → null). */
export function toNullableNumber(value: unknown): number | null {
  if (typeof value === 'number' && Number.isFinite(value)) return value;
  if (typeof value === 'string' && value.trim() !== '') {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : null;
  }
  return null;
}
