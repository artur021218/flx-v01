import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpStatus,
} from '@nestjs/common';
import { Response } from 'express';

import {
  PrismaClientKnownRequestError,
  PrismaClientValidationError,
} from '@prisma/client/runtime/library';

@Catch(
  PrismaClientKnownRequestError,
  PrismaClientValidationError,
)
export class PrismaExceptionFilter
  implements ExceptionFilter
{
  catch(
    exception:
      | PrismaClientKnownRequestError
      | PrismaClientValidationError,
    host: ArgumentsHost,
  ) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();

    let status = HttpStatus.INTERNAL_SERVER_ERROR;
    let message = 'Internal server error';

    if (
      exception instanceof PrismaClientKnownRequestError
    ) {
      switch (exception.code) {
        case 'P2002': {
          status = HttpStatus.CONFLICT;
          const target = (
            exception.meta?.target as string[]
          )?.join(', ');
          message = target
            ? `Unique constraint violation on ${target}`
            : 'Unique constraint violation';
          break;
        }
        case 'P2025': {
          status = HttpStatus.NOT_FOUND;
          message = 'Record not found';
          break;
        }
        case 'P2003': {
          status = HttpStatus.BAD_REQUEST;
          message = 'Foreign key constraint failed';
          break;
        }
        case 'P2014': {
          status = HttpStatus.BAD_REQUEST;
          message = 'Required relation violates constraint';
          break;
        }
      }
    }

    if (
      exception instanceof PrismaClientValidationError
    ) {
      status = HttpStatus.BAD_REQUEST;
      message = 'Invalid data provided';
    }

    response.status(status).json({
      statusCode: status,
      message,
      error: HttpStatus[status],
    });
  }
}