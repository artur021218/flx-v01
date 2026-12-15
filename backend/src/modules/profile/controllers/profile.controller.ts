import {
  Body,
  Controller,
  Get,
  Put,
  Patch,
  Post,
  Request,
  UseGuards,
} from '@nestjs/common';

import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';

import type { AuthenticatedRequest } from '../../identity/interfaces';

import { ProfileService } from '../services/profile.service';
import { OnboardingService } from '../services/onboarding.service';
import { UpdateProfileDto } from '../dto/update-profile.dto';
import { StartOnboardingDto, UpdateOnboardingDto } from '../dto/onboarding.dto';
import { UpdateLearningProfileDto } from '../dto/learning-profile.dto';
import { UpdatePreferencesDto } from '../dto/preferences.dto';

@Controller('profile')
@UseGuards(JwtAuthGuard)
export class ProfileController {
  constructor(
    private readonly profileService: ProfileService,
    private readonly onboardingService: OnboardingService,
  ) {}

  @Get('me')
  async getMe(@Request() req: AuthenticatedRequest) {
    return this.profileService.getMe(req.user.id);
  }

  @Put('me')
  async update(@Request() req: AuthenticatedRequest, @Body() dto: UpdateProfileDto) {
    return this.profileService.update(req.user.id, dto);
  }

 ﻿@Get('onboarding')
  async getOnboardingStatus(@Request() req: AuthenticatedRequest) {
    return this.onboardingService.getStatus(req.user.id);
  }

  @Post('onboarding/start')
  async startOnboarding(@Request() req: AuthenticatedRequest, @Body() dto: StartOnboardingDto) {
    return this.onboardingService.start(req.user.id, dto);
  }

  @Patch('onboarding')
  async updateOnboarding(@Request() req: AuthenticatedRequest, @Body() dto: UpdateOnboardingDto) {
    return this.onboardingService.complete(req.user.id, dto);
  }

  @Get('learning')
  async getLearningProfile(@Request() req: AuthenticatedRequest) {
    return this.profileService.getLearningProfile(req.user.id);
  }

  @Put('learning')
  async updateLearningProfile(@Request() req: AuthenticatedRequest, @Body() dto: UpdateLearningProfileDto) {
    return this.profileService.updateLearningProfile(req.user.id, dto);
  }

  @Get('preferences')
  async getPreferences(@Request() req: AuthenticatedRequest) {
    return this.profileService.getPreferences(req.user.id);
  }

  @Put('preferences')
  async updatePreferences(@Request() req: AuthenticatedRequest, @Body() dto: UpdatePreferencesDto) {
    return this.profileService.updatePreferences(req.user.id, dto);
  }
}