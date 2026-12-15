import * as fs from 'node:fs/promises';
import * as os from 'node:os';
import * as path from 'node:path';

jest.mock('../../speech/openai.client', () => ({
  openai: {
    audio: {
      speech: {
        create: jest.fn(),
      },
    },
  },
}));

import { TtsService } from './tts.service';
import { openai } from '../../speech/openai.client';

const mockedCreate = openai.audio.speech.create as jest.Mock;

describe('TtsService — Immersion V1.1 (voz real)', () => {
  const sessionId = 'sess-tts-123';
  const audioBytes = Buffer.from('fake-mp3-bytes');

  afterEach(() => {
    mockedCreate.mockReset();
  });

  beforeEach(async () => {
    // Garante teste isolado do cache em disco (os.tmpdir).
    const cacheDir = path.join(os.tmpdir(), 'flylang-immersion');
    try {
      for (const file of await fs.readdir(cacheDir)) {
        if (file.startsWith('sess-tts-123') || file.startsWith('sess-env-456')) {
          await fs.rm(path.join(cacheDir, file), { force: true });
        }
      }
    } catch {
      /* dir vazio/ausente */
    }
  });

  it('gera o áudio no cache-miss e retorna Buffer', async () => {
    mockedCreate.mockResolvedValue({ arrayBuffer: async () => audioBytes });

    const service = new TtsService();
    const result = await service.getAudio(sessionId, 'Hello, my name is Tom.');

    expect(Buffer.isBuffer(result)).toBe(true);
    expect(result).toEqual(audioBytes);
    expect(mockedCreate).toHaveBeenCalledTimes(1);
    expect(mockedCreate.mock.calls[0][0]).toMatchObject({
      model: 'tts-1',
      voice: 'alloy',
      input: 'Hello, my name is Tom.',
    });
  });

  it('reutiliza o cache (não chama o provider de novo em cache-hit)', async () => {
    mockedCreate.mockResolvedValue({ arrayBuffer: async () => audioBytes });
    const service = new TtsService();

    await service.getAudio(sessionId, 'Hello!');
    await service.getAudio(sessionId, 'Hello!');

    expect(mockedCreate).toHaveBeenCalledTimes(1);
  });

  it('usa fallback de config via env quando presente', async () => {
    const originalModel = process.env.FLYLANG_TTS_MODEL;
    const originalVoice = process.env.FLYLANG_TTS_VOICE;
    process.env.FLYLANG_TTS_MODEL = 'gpt-4o-mini-tts';
    process.env.FLYLANG_TTS_VOICE = 'nova';

    mockedCreate.mockResolvedValue({ arrayBuffer: async () => audioBytes });
    const service = new TtsService();

    const otherId = 'sess-env-456';
    await service.getAudio(otherId, 'Hello!');

    expect(mockedCreate.mock.calls[0][0]).toMatchObject({
      model: 'gpt-4o-mini-tts',
      voice: 'nova',
    });

    // limpa o cache criado
    const cacheFile = path.join(
      os.tmpdir(),
      'flylang-immersion',
      `${otherId}.mp3`,
    );
    await fs.rm(cacheFile, { force: true });

    if (originalModel === undefined) delete process.env.FLYLANG_TTS_MODEL;
    else process.env.FLYLANG_TTS_MODEL = originalModel;
    if (originalVoice === undefined) delete process.env.FLYLANG_TTS_VOICE;
    else process.env.FLYLANG_TTS_VOICE = originalVoice;
  });
});