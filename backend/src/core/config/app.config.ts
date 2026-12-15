import { registerAs } from '@nestjs/config';

export default registerAs('app', () => ({
  name: process.env.APP_NAME ?? 'FlyLang Backend',
  version: process.env.APP_VERSION ?? '0.1.0',
  environment: process.env.NODE_ENV ?? 'development',
  port: parseInt(process.env.PORT ?? '3000', 10),
  apiPrefix: process.env.API_PREFIX ?? 'api',
  timezone: process.env.APP_TIMEZONE ?? 'UTC',
  locale: process.env.APP_LOCALE ?? 'en',
}));