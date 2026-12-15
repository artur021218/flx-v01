import {
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';

import { ConfigService } from '@nestjs/config';

import { PassportStrategy } from '@nestjs/passport';

import {
  ExtractJwt,
  Strategy,
} from 'passport-jwt';

import { UserRepository } from '../repositories';
import { JwtPayload } from '../interfaces';

@Injectable()
export class JwtStrategy extends PassportStrategy(
  Strategy,
) {
  constructor(
    config: ConfigService,
    private readonly users: UserRepository,
  ) {
    super({
      jwtFromRequest:
        ExtractJwt.fromAuthHeaderAsBearerToken(),

      ignoreExpiration: false,

      secretOrKey:
        config.getOrThrow<string>('jwt.secret'),
    });
  }

  async validate(
    payload: JwtPayload,
  ) {
    console.log('JWT PAYLOAD:', payload);

    const user =
      await this.users.findById(payload.sub);

    console.log('JWT USER:', user);

    if (!user || !user.isActive) {
      throw new UnauthorizedException();
    }

    return user;
  }
}