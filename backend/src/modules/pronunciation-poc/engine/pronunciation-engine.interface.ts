/**
 * Tipos canônicos do POC de Pronunciation Assessment (FlyLang).
 *
 * Arquitetura preparada para futura Immersion: `PronunciationPocResult` é a
 * forma NORMALIZADA do FlyLang; os adapters a convertem a partir da resposta
 * bruta de cada engine (Speechace / Azure). Nenhuma pontuação é fabricada:
 * campos ausentes na resposta da engine permanecem null.
 */

export type PocEngineId = 'speechace' | 'azure';

export interface PronunciationWordResult {
  word: string;
  score: number | null;
  errorType: string | null;
}

export interface PronunciationPhonemeResult {
  phoneme: string;
  score: number | null;
  errorType: string | null;
  word: string | null;
}

export interface PronunciationErrorResult {
  errorType: string;
  word: string | null;
  phoneme: string | null;
  message: string | null;
}

export interface PronunciationPocResult {
  engine: PocEngineId;
  engineVersion: string | null;
  referenceText: string;
  language: string;
  variant: string;
  overallScore: number | null;
  pronunciationScore: number | null;
  fluencyScore: number | null;
  completenessScore: number | null;
  wordResults: PronunciationWordResult[];
  phonemeResults: PronunciationPhonemeResult[];
  errors: PronunciationErrorResult[];
  latencyMs: number;
  /** Resposta bruta da engine — uso diagnóstico (tooling). NUNCA exibir na UI. */
  rawResponse: unknown;
}

export interface PronunciationEngine {
  readonly id: PocEngineId;
  /** Engine só executa com credenciais presentes no ambiente (env). */
  isConfigured(): boolean;
  assess(input: {
    audio: Buffer;
    mimeType: string;
    filename: string;
    referenceText: string;
    language: string;
    variant: string;
  }): Promise<PronunciationPocResult>;
}

/** Referência arquitetural (sem migration no POC): forma futura de frase.
 *  PronunciationPhrase poderá ser usada por Immersion, exercícios, revisão,
 *  conversação e atividades de pronúncia — não presa a uma tela de teste. */
export interface PronunciationPhraseConcept {
  id: string;
  text: string;
  languageCode: string;
  variantCode: string;
  cefrLevel: string;
  contentDomain: string;
  category: string;
  difficulty: string;
  audioUrl: string | null;
  isActive: boolean;
}
