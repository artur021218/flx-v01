import { Injectable, NotFoundException } from '@nestjs/common';

import { ProfileRepository } from '../repositories/profile.repository';
import { UpdateProfileDto } from '../dto/update-profile.dto';
import { ProfileResponse } from '../responses/profile.response';
import { UpdateLearningProfileDto } from '../dto/learning-profile.dto';
import { UpdatePreferencesDto } from '../dto/preferences.dto';

@Injectable()
export class ProfileService {
  constructor(private readonly profileRepository: ProfileRepository) {}

  async getMe(userId: string): Promise<ProfileResponse> {
    const profile = await this.profileRepository.findByUserId(userId);
    if (!profile) throw new NotFoundException('Profile not found');
    return new ProfileResponse(profile);
  }

  async update(userId: string, dto: UpdateProfileDto): Promise<ProfileResponse> {
    const profile = await this.profileRepository.findByUserId(userId);
    if (!profile) throw new NotFoundException('Profile not found');
    const updated = await this.profileRepository.update(userId, dto);
    return new ProfileResponse(updated);
  }

  async getLearningProfile(userId: string) {
    const profile = await this.profileRepository.findByUserId(userId);
    if (!profile) throw new NotFoundException('Profile not found');
    return this.profileRepository.getLearningProfile(userId);
  }

  async updateLearningProfile(userId: string, dto: UpdateLearningProfileDto) {
    const profile = await this.profileRepository.findByUserId(userId);
    if (!profile) throw new NotFoundException('Profile not found');
    return this.profileRepository.upsertLearningProfile(userId, dto);
  }

  async getPreferences(userId: string) {
    const profile = await this.profileRepository.findByUserId(userId);
    if (!profile) throw new NotFoundException('Profile not found');
    return this.profileRepository.getPreferences(userId);
  }

  async updatePreferences(userId: string, dto: UpdatePreferencesDto) {
    const profile = await this.profileRepository.findByUserId(userId);
    if (!profile) throw new NotFoundException('Profile not found');
    return this.profileRepository.upsertPreferences(userId, dto);
  }
}