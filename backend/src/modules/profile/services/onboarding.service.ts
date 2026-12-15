import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { ProfileRepository } from '../repositories/profile.repository';
import { StartOnboardingDto, UpdateOnboardingDto } from '../dto/onboarding.dto';
import { LanguagesService } from './languages.service';

@Injectable()
export class OnboardingService {
  constructor(
    private readonly profileRepository: ProfileRepository,
    private readonly languagesService: LanguagesService,
  ) {}

  async getStatus(userId: string) {
    const profile = await this.profileRepository.findWithRelations(userId);
    if (!profile) throw new NotFoundException('Profile not found');

    const nativeVariant = await this.languagesService.resolveVariant(profile.nativeLanguage, profile.nativeVariant);
    const targetVariant = await this.languagesService.resolveVariant(profile.targetLanguage, profile.targetVariant);

    return {
      onboardingCompleted: profile.onboardingCompleted,
      nativeLanguage: profile.nativeLanguage,
      nativeVariant,
      targetLanguage: profile.targetLanguage,
      targetVariant,
      goal: profile.goal,
      dailyMinutes: profile.dailyMinutes,
      proficiencyLevel: profile.proficiencyLevel,
      interests: Array.isArray(profile.interests) ? profile.interests : [],
      avatarUrl: profile.avatarUrl,
      avatarBackgroundColor: profile.avatarBackgroundColor,
      timezone: profile.timeZone,
      country: profile.country,
    };
  }

  async start(userId: string, dto: StartOnboardingDto) {
    const profile = await this.profileRepository.findWithRelations(userId);
    if (!profile) throw new NotFoundException('Profile not found');
    if (profile.onboardingCompleted) throw new BadRequestException('Onboarding already completed');

    const native = await this._resolveLanguage('nativo', dto.nativeLanguage, dto.nativeVariant ?? null);
    const target = await this._resolveLanguage('alvo', dto.targetLanguage, dto.targetVariant ?? null);

    await this.profileRepository.update(userId, {
      nativeLanguage: dto.nativeLanguage,
      nativeVariant: native.variant ?? undefined,
      targetLanguage: dto.targetLanguage,
      targetVariant: target.variant ?? undefined,
      goal: dto.goal,
      dailyMinutes: dto.dailyMinutes,
      timeZone: dto.timezone,
      country: dto.country,
      onboardingCompleted: false,
    });

    return { studentId: userId, completed: false, nextStep: 'learning-profile' };
  }

  async complete(userId: string, dto: UpdateOnboardingDto) {
    const profile = await this.profileRepository.findWithRelations(userId);
    if (!profile) throw new NotFoundException('Profile not found');

    const native = await this._resolveLanguage('nativo', dto.nativeLanguage, dto.nativeVariant ?? null);
    const target = await this._resolveLanguage('alvo', dto.targetLanguage, dto.targetVariant ?? null);

    await this.profileRepository.update(userId, {
      nativeLanguage: dto.nativeLanguage,
      nativeVariant: native.variant ?? undefined,
      targetLanguage: dto.targetLanguage,
      targetVariant: target.variant ?? undefined,
      goal: dto.goal,
      dailyMinutes: dto.dailyMinutes,
      proficiencyLevel: dto.proficiencyLevel,
      interests: dto.interests,
      avatarUrl: dto.avatarUrl,
      avatarBackgroundColor: dto.avatarBackgroundColor,
      timeZone: dto.timezone,
      country: dto.country,
      onboardingCompleted: true,
    });

    return { studentId: userId, completed: true, nextStep: 'home' };
  }

  private async _resolveLanguage(role: string, language: string, variant: string | null): Promise<{ language: string; variant: string | null }> {
    const resolved = await this.languagesService.validateAndResolve(language, variant);
    if (!resolved) throw new BadRequestException(`Idioma ${role} invalido ou nao cadastrado no catalogo`);
    return resolved;
  }
}