import { Module } from '@nestjs/common';
import { PronunciationPocController } from './controller/pronunciation-poc.controller';
import { PronunciationPocService } from './service/pronunciation-poc.service';
import { AzurePronunciationEngine } from './engine/azure.pronunciation-engine';
import { SpeechacePronunciationEngine } from './engine/speechace.pronunciation-engine';

/**
 * Módulo ISOLADO do POC de pronúncia. Não é importado pelo fluxo de produção
 * (Gold Path) — apenas pela AppModule para expor as rotas de avaliação.
 * Nenhuma tabela/migration/Assessment oficial é tocada.
 */
@Module({
  controllers: [PronunciationPocController],
  providers: [
    PronunciationPocService,
    AzurePronunciationEngine,
    SpeechacePronunciationEngine,
  ],
  exports: [PronunciationPocService],
})
export class PronunciationPocModule {}
