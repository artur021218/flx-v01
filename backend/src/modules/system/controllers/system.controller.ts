import { Controller, Get } from '@nestjs/common';

@Controller('system')
export class SystemController {
  @Get('status')
  async getStatus() {
    // ponytail: hardcoded until UX-030.XXX for system-config table is implemented
    return {
      maintenance: false,
      estimatedReturn: null,
      message: null,
    };
  }
}
