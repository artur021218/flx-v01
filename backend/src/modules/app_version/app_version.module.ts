
import { Module } from '@nestjs/common';
import { AppVersionController } from './controllers/app_version.controller';

@Module({ controllers: [AppVersionController] })
export class AppVersionModule {}
