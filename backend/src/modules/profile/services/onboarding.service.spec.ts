import { OnboardingService } from './onboarding.service';
import { ProfileRepository } from '../repositories/profile.repository';
import { LanguagesService } from './languages.service';

describe('OnboardingService', () => {
  const profile = {
    onboardingCompleted: false,
    nativeLanguage: 'Português',
    nativeVariant: null,
    targetLanguage: 'Inglês',
    targetVariant: null,
    goal: 'conversation',
    dailyMinutes: 20,
    timezone: 'America/Sao_Paulo',
    timeZone: 'America/Sao_Paulo',
    country: 'BR',
    proficiencyLevel: 'Intermediário',
    interests: ['Tecnologia', 'Viagens'],
    avatarUrl: 'avatar_f1.png',
    avatarBackgroundColor: '#FFFF9800',
  };

  function setup() {
    const repository = {
      findWithRelations: jest.fn().mockResolvedValue(profile),
      update: jest.fn().mockResolvedValue(profile),
    } as unknown as jest.Mocked<ProfileRepository>;

    const languagesService = {
      resolveVariant: jest.fn(async (_language: string | null, variant: string | null) =>
        variant ?? 'pt-STD',
      ),
      validateAndResolve: jest.fn(async (language: string | null, variant: string | null) =>
        language
          ? { language, variant: variant ?? (language === 'Português' ? 'pt-STD' : 'en-STD') }
          : null,
      ),
    } as unknown as jest.Mocked<LanguagesService>;

    return {
      repository,
      service: new OnboardingService(repository, languagesService),
    };
  }

  it('returns every persisted onboarding answer for re-entry', async () => {
    const { service } = setup();

    await expect(service.getStatus('student-1')).resolves.toMatchObject({
      nativeLanguage: 'Português',
      nativeVariant: 'pt-STD',
      targetLanguage: 'Inglês',
      targetVariant: 'pt-STD',
      goal: 'conversation',
      dailyMinutes: 20,
      proficiencyLevel: 'Intermediário',
      interests: ['Tecnologia', 'Viagens'],
      avatarUrl: 'avatar_f1.png',
      avatarBackgroundColor: '#FFFF9800',
    });
  });

  it('persists every answer and completes onboarding in one update', async () => {
    const { service, repository } = setup();
    const dto = {
      nativeLanguage: 'Português',
      targetLanguage: 'Inglês',
      goal: 'business',
      dailyMinutes: 30,
      proficiencyLevel: 'Avançado',
      interests: ['Negócios', 'Tecnologia'],
      avatarUrl: 'avatar_m1.png',
      avatarBackgroundColor: '#FF2196F3',
      timezone: 'America/Sao_Paulo',
      country: 'BR',
    };

    await service.complete('student-1', dto);

    expect(repository.update).toHaveBeenCalledTimes(1);
    expect(repository.update).toHaveBeenCalledWith('student-1', {
      nativeLanguage: 'Português',
      nativeVariant: 'pt-STD',
      targetLanguage: 'Inglês',
      targetVariant: 'en-STD',
      goal: 'business',
      dailyMinutes: 30,
      proficiencyLevel: 'Avançado',
      interests: ['Negócios', 'Tecnologia'],
      avatarUrl: 'avatar_m1.png',
      avatarBackgroundColor: '#FF2196F3',
      timeZone: 'America/Sao_Paulo',
      country: 'BR',
      onboardingCompleted: true,
    });
  });
});