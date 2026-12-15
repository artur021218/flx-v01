export class RefreshResponse {
  constructor(
    public readonly accessToken: string,
    public readonly refreshToken: string,
  ) {}
}