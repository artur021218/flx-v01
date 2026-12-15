export interface AuthTokensResponse {
  accessToken: string;
  refreshToken: string;
}

export interface AuthUserResponse {
  id: string;
  email: string;
  firstName?: string;
  lastName?: string;
}

export interface LoginResponse {
  user: AuthUserResponse;
  tokens: AuthTokensResponse;
}

export interface RegisterResponse {
  user: AuthUserResponse;
  tokens: AuthTokensResponse;
}

export interface RefreshTokenResponse {
  accessToken: string;
  refreshToken: string;
}