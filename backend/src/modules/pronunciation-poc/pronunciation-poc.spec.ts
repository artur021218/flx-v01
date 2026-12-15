import { NotFoundException, ServiceUnavailableException } from '@nestjs/common';
import { AzurePronunciationEngine } from './engine/azure.pronunciation-engine';
import { SpeechacePronunciationEngine } from './engine/speechace.pronunciation-engine';
import { PronunciationPocService } from './service/pronunciation-poc.service';

/**
 * Testes do POC de pronúncia — validam o PLUMBING e a NORMALIZAÇÃO.
 *
 * IMPORTANTE: nenhum destes testes chama as engines reais nem fabrica
 * resultado real. A camada HTTP (global.fetch) é mockada com payloads fixos
 * apenas para validar o parse/normalização para o modelo FlyLang. As chaves
 * usadas são dummies locais de construção de request — nunca segredos reais,
 * nunca persistidas fora do teste.
 */

describe('PronunciationPocModule', () => {
  const envBackup: Record<string, string | undefined> = {};

  beforeEach(() => {
    envBackup.SPEECHACE_API_KEY = process.env.SPEECHACE_API_KEY;
    envBackup.AZURE_SPEECH_KEY = process.env.AZURE_SPEECH_KEY;
    envBackup.AZURE_SPEECH_REGION = process.env.AZURE_SPEECH_REGION;
    delete process.env.SPEECHACE_API_KEY;
    delete process.env.AZURE_SPEECH_KEY;
    delete process.env.AZURE_SPEECH_REGION;
  });

  afterEach(() => {
    process.env.SPEECHACE_API_KEY = envBackup.SPEECHACE_API_KEY;
    process.env.AZURE_SPEECH_KEY = envBackup.AZURE_SPEECH_KEY;
    process.env.AZURE_SPEECH_REGION = envBackup.AZURE_SPEECH_REGION;
  });

  afterEach(() => {
    (globalThis as any).fetch = undefined;
    jest.restoreAllMocks();
  });

  function audioFixture(): Express.Multer.File {
    return {
      buffer: Buffer.from('RIFF-fake-wav'),
      mimetype: 'audio/wav',
      originalname: 'poc.wav',
      size: 12,
    } as Express.Multer.File;
  }

  it('listEngines reflete a configuração do ambiente (sem chaves → false)', async () => {
    const service = new PronunciationPocService(
      new AzurePronunciationEngine(),
      new SpeechacePronunciationEngine(),
    );
    const engines = service.listEngines();
    expect(engines).toEqual([
      { id: 'azure', configured: false },
      { id: 'speechace', configured: false },
    ]);
  });

  it('com env de Azure presente, azure fica configured', async () => {
    process.env.AZURE_SPEECH_KEY = 'dummy';
    process.env.AZURE_SPEECH_REGION = 'westeurope';
    const service = new PronunciationPocService(
      new AzurePronunciationEngine(),
      new SpeechacePronunciationEngine(),
    );
    const engines = service.listEngines();
    expect(engines.find((e) => e.id === 'azure')?.configured).toBe(true);
    expect(engines.find((e) => e.id === 'speechace')?.configured).toBe(false);
  });
  it('assess com frase desconhecida → NotFound', async () => {
    const service = new PronunciationPocService(
      new AzurePronunciationEngine(),
      new SpeechacePronunciationEngine(),
    );
    await expect(
      service.assess({
        engine: 'azure',
        phraseId: 'nope-99',
        variant: 'en-US',
        file: audioFixture(),
      }),
    ).rejects.toBeInstanceOf(NotFoundException);
  });

  it('assess com engine não configurada → 503 (sem simulação)', async () => {
    const service = new PronunciationPocService(
      new AzurePronunciationEngine(),
      new SpeechacePronunciationEngine(),
    );
    await expect(
      service.assess({
        engine: 'azure',
        phraseId: 'sports-01',
        variant: 'en-US',
        file: audioFixture(),
      }),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);
  });

  it('normaliza Azure: overall/accuracy/fluency/completeness, palavras e fonemas', async () => {
    process.env.AZURE_SPEECH_KEY = 'dummy';
    process.env.AZURE_SPEECH_REGION = 'westeurope';

    const azurePayload = {
      RecognitionStatus: 'Success',
      NBest: [
        {
          Confidence: 0.9,
          Lexical: 'hello world',
          Words: [
            {
              Word: 'hello',
              PronunciationAssessment: { Accuracy: 95.0, ErrorType: 'None' },
              Phonemes: [
                { Phoneme: 'h', Accuracy: 98.0, ErrorType: 'None' },
                { Phoneme: 'ah', Accuracy: 90.0, ErrorType: 'None' },
              ],
            },
            {
              Word: 'world',
              PronunciationAssessment: {
                Accuracy: 45.0,
                ErrorType: 'Mispronunciation',
              },
              Phonemes: [
                { Phoneme: 'w', Accuracy: 40.0, ErrorType: 'Mispronunciation' },
              ],
            },
          ],
          PronunciationAssessment: {
            Accuracy: 70.0,
            Fluency: 82.0,
            Completeness: 100.0,
            PronScore: 72.0,
          },
        },
      ],
    };

    (globalThis as any).fetch = jest.fn().mockResolvedValue({
      status: 200,
      text: async () => JSON.stringify(azurePayload),
    });

    const engine = new AzurePronunciationEngine();
    const result = await engine.assess({
      audio: audioFixture().buffer,
      mimeType: 'audio/wav',
      filename: 'poc.wav',
      referenceText: 'hello world',
      language: 'en',
      variant: 'en-US',
    });

    expect(result.overallScore).toBe(72); // PronScore
    expect(result.pronunciationScore).toBe(70); // Accuracy
    expect(result.fluencyScore).toBe(82);
    expect(result.completenessScore).toBe(100);
    expect(result.wordResults).toHaveLength(2);
    expect(result.wordResults[1]).toEqual({
      word: 'world',
      score: 45,
      errorType: 'Mispronunciation',
    });
    expect(result.phonemeResults).toHaveLength(3);
    expect(result.phonemeResults[2]).toEqual({
      phoneme: 'w',
      score: 40,
      errorType: 'Mispronunciation',
      word: 'world',
    });
    // errors derivados dos errorType explícitos (nunca fabricados)
    expect(result.errors.some((e) => e.word === 'world')).toBe(true);

    const fetchMock = (globalThis as any).fetch as jest.Mock;
    const [url, init] = fetchMock.mock.calls[0];
    expect(String(url)).toContain('westeurope.stt.speech.microsoft.com');
    expect(String(url)).toContain('language=en-US');
    expect(init.headers['Ocp-Apim-Subscription-Key']).toBe('dummy');
    expect(init.headers['Pronunciation-Assessment']).toBeTruthy();
  });

  it('normaliza Azure REST format (campos achatados como recebido ao vivo)', async () => {
    process.env.AZURE_SPEECH_KEY = 'dummy';
    process.env.AZURE_SPEECH_REGION = 'westeurope';

    // Formato REAL observado na resposta REST short-audio (sem bloco
    // PronunciationAssessment aninhado; campos achatados no NBest/Words).
    const azureRestPayload = {
      RecognitionStatus: 'Success',
      Offset: 37300000,
      Duration: 3200000,
      DisplayText: 'I play football on weekends.',
      SNR: 8.88,
      NBest: [
        {
          Confidence: 0.8,
          Lexical: 'i play football on weekends',
          AccuracyScore: 82,
          FluencyScore: 74,
          CompletenessScore: 100,
          PronScore: 80,
          Words: [
            {
              Word: 'i',
              AccuracyScore: 95,
              ErrorType: 'None',
              Phonemes: [{ Phoneme: 'ay', AccuracyScore: 95 }],
            },
            {
              Word: 'football',
              AccuracyScore: 62,
              ErrorType: 'Mispronunciation',
              Phonemes: [{ Phoneme: 'f', AccuracyScore: 55 }],
            },
          ],
        },
      ],
    };

    (globalThis as any).fetch = jest.fn().mockResolvedValue({
      status: 200,
      text: async () => JSON.stringify(azureRestPayload),
    });

    const engine = new AzurePronunciationEngine();
    const result = await engine.assess({
      audio: audioFixture().buffer,
      mimeType: 'audio/wav',
      filename: 'poc.wav',
      referenceText: 'I play football on weekends.',
      language: 'en',
      variant: 'en-GB',
    });

    expect(result.overallScore).toBe(80); // PronScore achatado
    expect(result.pronunciationScore).toBe(82); // AccuracyScore achatado
    expect(result.fluencyScore).toBe(74);
    expect(result.completenessScore).toBe(100);
    expect(result.wordResults).toHaveLength(2);
    expect(result.wordResults[0]).toEqual({
      word: 'i',
      score: 95,
      errorType: 'None',
    });
    expect(result.wordResults[1]).toEqual({
      word: 'football',
      score: 62,
      errorType: 'Mispronunciation',
    });
    expect(result.phonemeResults[0]).toEqual({
      phoneme: 'ay',
      score: 95,
      errorType: null,
      word: 'i',
    });
    expect(result.errors.some((e) => e.word === 'football')).toBe(true);
  });

  it('normaliza Speechace: score geral, fluency e scores por palavra', async () => {
    process.env.SPEECHACE_API_KEY = 'dummy';

    const speechacePayload = {
      text_score: {
        sentence_score_list: [
          {
            id: 1,
            overall_pronunciation_score: 93,
            fluency_score: 88,
            word_score_list: [
              { word: 'football', pronunciation_score: 72 },
              { word: 'weekends', pronunciation_score: 88 },
            ],
          },
        ],
      },
    };

    (globalThis as any).fetch = jest.fn().mockResolvedValue({
      status: 200,
      text: async () => JSON.stringify(speechacePayload),
    });

    const engine = new SpeechacePronunciationEngine();
    const result = await engine.assess({
      audio: audioFixture().buffer,
      mimeType: 'audio/wav',
      filename: 'poc.wav',
      referenceText: 'I play football on weekends.',
      language: 'en',
      variant: 'en-GB',
    });

    expect(result.overallScore).toBe(93);
    expect(result.pronunciationScore).toBe(93);
    expect(result.fluencyScore).toBe(88);
    expect(result.completenessScore).toBeNull(); // não fornecido pelo plano
    expect(result.wordResults).toHaveLength(2);
    expect(result.wordResults[0]).toEqual({
      word: 'football',
      score: 72,
      errorType: null,
    });
    expect(result.errors).toHaveLength(0); // sem errorType explícito

    const fetchMock = (globalThis as any).fetch as jest.Mock;
    const [url] = fetchMock.mock.calls[0];
    expect(String(url)).toContain('api.speechace.co/api/scoring/text/v9/json');
    expect(String(url)).toContain('dialect=en-gb');
    expect(String(url)).toContain('key=dummy');
  });

  it('campos ausentes viram null (nunca 0 fabricado)', async () => {
    process.env.SPEECHACE_API_KEY = 'dummy';
    (globalThis as any).fetch = jest.fn().mockResolvedValue({
      status: 200,
      text: async () => JSON.stringify({ text_score: {} }),
    });
    const engine = new SpeechacePronunciationEngine();
    const result = await engine.assess({
      audio: audioFixture().buffer,
      mimeType: 'audio/wav',
      filename: 'poc.wav',
      referenceText: 'x',
      language: 'en',
      variant: 'en-US',
    });
    expect(result.overallScore).toBeNull();
    expect(result.fluencyScore).toBeNull();
    expect(result.wordResults).toEqual([]);
  });
});
