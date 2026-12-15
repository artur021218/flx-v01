import { Controller, Get, UseGuards } from '@nestjs/common';

import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import { LanguagesService } from '../services/languages.service';

@Controller('languages')
@UseGuards(JwtAuthGuard)
export class LanguagesController {
  constructor(private readonly languagesService: LanguagesService) {}

  @Get()
  async list() {
    return this.languagesService.list();
  }
}