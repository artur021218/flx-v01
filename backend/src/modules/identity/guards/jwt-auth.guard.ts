import {
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';

import { AuthGuard } from '@nestjs/passport';

@Injectable()
export class JwtAuthGuard extends AuthGuard('jwt') {
  canActivate(context: ExecutionContext) {
  const request = context.switchToHttp().getRequest();

  console.log(
    'AUTH HEADER:',
    request.headers.authorization,
  );

  console.log('JwtAuthGuard.canActivate');

  return super.canActivate(context);
}

  handleRequest(
    err: any,
    user: any,
    info: any,
  ) {
    console.log('JWT ERROR:', err);
    console.log('JWT USER:', user);
    console.log('JWT INFO:', info);

    if (err || !user) {
      throw err || new UnauthorizedException(info?.message);
    }

    return user;
  }
}