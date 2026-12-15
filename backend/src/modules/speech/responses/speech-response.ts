export class SpeechResponse {
  constructor(
    public readonly text: string,
    public readonly confidence: number,
    public readonly duration: number,
  ) {}
}