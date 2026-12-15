import { Module } from '@nestjs/common';

import { ProfileController } from './controllers/profile.controller';
import { LanguagesController } from './controllers/languages.controller';
import { ProfileService } from './services/profile.service';
import { OnboardingService } from './services/onboarding.service';
import { LanguagesService } from './services/languages.service';
import { ProfileRepository } from './repositories/profile.repository';
import { LanguagesRepository } from './repositories/languages.repository';

@Module({
  controllers: [ProfileController, LanguagesController],

  providers: [ProfileService, OnboardingService, LanguagesService, ProfileRepository, LanguagesRepository],

  exports: [ProfileService, OnboardingService, LanguagesService, ProfileRepository, LanguagesRepository],
})
export class ProfileModule {}
