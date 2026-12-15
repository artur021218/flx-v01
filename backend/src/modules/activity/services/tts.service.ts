import { Injectable, Logger } from '@nestjs/common';
import * as fs from 'node:fs/promises';
import * as os from 'node:os';
import * as path from 'node:path';

import { openai } from '../../speech/openai.client';

/**
 * Immersion V1.1 — Voz real (TTS).
 *
 * Texto da Immersion → TTS → áudio natural → PlayerService existente.
 *
 * - Reutiliza o cliente OpenAI já existente no projeto (speech/openai.client).
 * - Interfacing mínima `synthesize(text)` → Buffer permite troca futura de
 *   provider sem acoplar a pedagogia ao provider (a Immersion não conhece
 *   TTS; chama `synthesize`).
 * - O áudio gerado é cacheado em `os.tmpdir()/flylang-immersion/<hash>.mp3`
 *   (leve, sem arquitetura de storage/CDN; não polui o working tree). Re-gera
 *   se o cache desaparecer (ex.: reboot) — comportamento honesto de V1.
 * - Config via env com defaults coerentes ao projeto:
 *     FLYLANG_TTS_MODEL=tts-1 | FLYLANG_TTS_VOICE=alloy
 */
@Injectable()
export class TtsService {
  private readonly logger = new Logger(TtsService.name);

  private get model(): string {
    return process.env.FLYLANG_TTS_MODEL ?? 'tts-1';
  }

  private get voice(): string {
    return process.env.FLYLANG_TTS_VOICE ?? 'alloy';
  }

  private cacheDir(): string {
    return path.join(os.tmpdir(), 'flylang-immersion');
  }

  private cacheFile(sessionId: string, speed: number): string {
    // Sanitiza o sessionId (UUID) e inclui a velocidade no nome do cache.
    const safe = sessionId.replace(/[^a-zA-Z0-9-]/g, '');
    return path.join(this.cacheDir(), `${safe}-${speed}.mp3`);
  }

  /** Gera (ou reutiliza do cache) o áudio MP3 da narração. */
  async getAudio(sessionId: string, text: string, speed = 1.0): Promise<Buffer> {
    const file = this.cacheFile(sessionId, speed);

    try {
      const existing = await fs.readFile(file);
      return existing;
    } catch {
      // cache miss → gera
    }

    this.logger.log(
      `Immersion TTS: gerando áudio para sessão ${sessionId} (speed=${speed})`,
    );
    const response = await openai.audio.speech.create({
      model: this.model,
      voice: this.voice,
      input: text,
      speed,
    });

    // SDK v7: resposta binária em ArrayBuffer/Buffer.
    const buffer = Buffer.from(await response.arrayBuffer());

    await fs.mkdir(this.cacheDir(), { recursive: true });
    await fs.writeFile(file, buffer);

    return buffer;
  }
}