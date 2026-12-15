import { UserResponse } from './user.response';

export class LoginResponse {
  constructor(
    public readonly accessToken: string,
    public readonly refreshToken: string,
    public readonly user: UserResponse,
  ) {}
}