import {
  BadRequestException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import {
  PronunciationEngine,
  PronunciationPocResult,
  PocEngineId,
} from '../engine/pronunciation-engine.interface';
import { AzurePronunciationEngine } from '../engine/azure.pronunciation-engine';
import { SpeechacePronunciationEngine } from '../engine/speechace.pronunciation-engine';
import { findPocPhrase, POC_PHRASES, PocPhrase } from '../data/poc-phrases';

export interface PocEngineStatus {
  id: PocEngineId;
  configured: boolean;
}

@Injectable()
export class PronunciationPocService {
  constructor(
    private readonly azureEngine: AzurePronunciationEngine,
    private readonly speechaceEngine: SpeechacePronunciationEngine,
  ) {}

  private get engines(): Record<PocEngineId, PronunciationEngine> {
    return {
      azure: this.azureEngine,
      speechace: this.speechaceEngine,
    };
  }

  listEngines(): PocEngineStatus[] {
    return (Object.values(this.engines) as PronunciationEngine[]).map(
      (engine) => ({
        id: engine.id,
        configured: engine.isConfigured(),
      }),
    );
  }

  listPhrases(): readonly PocPhrase[] {
    return POC_PHRASES;
  }

  /**
   * Avalia uma gravação real contra a frase de referência na engine/variante
   * escolhidas. Áudio nunca é retido; resultado normalizado é devolvido.
   */
  async assess(input: {
    engine: PocEngineId;
    phraseId: string;
    variant: 'en-US' | 'en-GB';
    file: Express.Multer.File;
  }): Promise<PronunciationPocResult> {
    const phrase = findPocPhrase(input.phraseId);
    if (!phrase) {
      throw new NotFoundException('Frase do POC não encontrada.');
    }
    if (!(phrase.variants as readonly string[]).includes(input.variant)) {
      throw new BadRequestException(
        `Variante ${input.variant} indisponível para a frase ${phrase.id}.`,
      );
    }

    const engine = this.engines[input.engine];
    if (!engine) {
      throw new BadRequestException('Engine de pronúncia desconhecida.');
    }
    if (!engine.isConfigured()) {
      throw new ServiceUnavailableException(
        `Engine ${engine.id} não configurada (adicione as env vars e reinicie o backend).`,
      );
    }

    if (!input.file?.buffer || input.file.buffer.length === 0) {
      throw new BadRequestException('Áudio vazio ou ausente.');
    }

    // Formato do recorder do FlyLang: WAV PCM16 16kHz mono. Conversão de
    // formato (se engine exigir) acontece apenas dentro do adapter.
    return engine.assess({
      audio: input.file.buffer,
      mimeType: input.file.mimetype || 'audio/wav',
      filename: input.file.originalname || 'poc.wav',
      referenceText: phrase.text,
      language: phrase.language,
      variant: input.variant,
    });
  }
}
