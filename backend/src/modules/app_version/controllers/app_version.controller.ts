import { Controller, Get } from '@nestjs/common';

@Controller('app')
export class AppVersionController {
  @Get('version')
  async getVersion() {
    return {
      current: '1.0.0',
      minimum: '1.0.0',
      latest: '1.0.0',
      forceUpdate: false,
      storeUrl: 'https://play.google.com/store/apps/details?id=com.flylang.app',
    };
  }
}