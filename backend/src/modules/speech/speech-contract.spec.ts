/**
 * Speech API Contract Validation
 *
 * Validates that SpeechResponse serializes to the exact JSON shape
 * expected by the Flutter SpeechResult.fromJson:
 *   { text: string, confidence: number, duration: number }
 *
 * Run: npx jest --testPathPattern speech-contract --forceExit
 */
import { SpeechResponse } from './responses';

describe('SpeechResponse – API contract', () => {
  it('serializes to { text, confidence, duration } matching Flutter SpeechResult.fromJson', () => {
    const response = new SpeechResponse('Hello world', 1.0, 0);

    // JSON.stringify / parse simulates what NestJS Express serializer sends over the wire
    const json = JSON.parse(JSON.stringify(response)) as Record<string, unknown>;

    // Flutter reads: json['text'], json['confidence'], json['duration']
    expect(json).toEqual({
      text: 'Hello world',
      confidence: 1.0,
      duration: 0,
    });

    // Explicit key presence check (no extra / missing fields)
    expect(Object.keys(json).sort()).toEqual(['confidence', 'duration', 'text']);
  });

  it('confidence and duration are numbers (Flutter casts as num)', () => {
    const response = new SpeechResponse('Test', 0.95, 3200);
    const json = JSON.parse(JSON.stringify(response)) as Record<string, unknown>;

    expect(typeof json['confidence']).toBe('number');
    expect(typeof json['duration']).toBe('number');
    expect(typeof json['text']).toBe('string');
  });
});
