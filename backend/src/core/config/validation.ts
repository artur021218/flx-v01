import * as Joi from 'joi';

export const validationSchema = Joi.object({
  NODE_ENV: Joi.string()
    .valid('development', 'test', 'production')
    .default('development'),

  PORT: Joi.number().default(3000),

  APP_NAME: Joi.string().default('FlyLang Backend'),

  APP_VERSION: Joi.string().default('0.1.0'),

  API_PREFIX: Joi.string().default('api'),

  DATABASE_URL: Joi.string().required(),

  JWT_SECRET: Joi.string().required(),

  JWT_REFRESH_SECRET: Joi.string().required(),

  JWT_EXPIRES: Joi.string().default('15m'),

  JWT_REFRESH_EXPIRES: Joi.string().default('7d'),

  OPENAI_API_KEY: Joi.string().required(),

  // POC Pronunciation Assessment — opcionais; sem elas os endpoints de
  // avaliação respondem 503 (engine não configurada) — nunca chave fake.
  SPEECHACE_API_KEY: Joi.string().optional().allow(''),
  AZURE_SPEECH_KEY: Joi.string().optional().allow(''),
  AZURE_SPEECH_REGION: Joi.string().optional().allow(''),
});
