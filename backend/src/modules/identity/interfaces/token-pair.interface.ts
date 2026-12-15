export interface TokenInfo {
  token: string;
  expiresAt: Date;
}

export interface TokenPair {
  access: TokenInfo;
  refresh: TokenInfo;
}