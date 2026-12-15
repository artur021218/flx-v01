import { validate } from 'class-validator';
import { UpdateOnboardingDto } from './onboarding.dto';

describe('UpdateOnboardingDto', () => {
  it('accepts the complete Flutter onboarding payload', async () => {
    const dto = Object.assign(new UpdateOnboardingDto(), {
      nativeLanguage: 'Português',
      targetLanguage: 'Inglês',
      goal: 'conversation',
      dailyMinutes: 20,
      proficiencyLevel: 'Intermediário',
      interests: ['Tecnologia', 'Viagens'],
      avatarUrl: 'avatar_f1.png',
      avatarBackgroundColor: '#FF2196F3',
    });

    await expect(validate(dto)).resolves.toEqual([]);
  });

  it('rejects more than three interests and non-ARGB colors', async () => {
    const dto = Object.assign(new UpdateOnboardingDto(), {
      nativeLanguage: 'Português',
      targetLanguage: 'Inglês',
      goal: 'conversation',
      dailyMinutes: 20,
      proficiencyLevel: 'Intermediário',
      interests: ['A', 'B', 'C', 'D'],
      avatarUrl: 'avatar_f1.png',
      avatarBackgroundColor: '#2196F3',
    });

    await expect(validate(dto)).resolves.toHaveLength(2);
  });

  it('rejects empty mandatory strings (no silent defaults)', async () => {
    const dto = Object.assign(new UpdateOnboardingDto(), {
      nativeLanguage: '',
      targetLanguage: '',
      goal: 'conversation',
      dailyMinutes: 20,
      proficiencyLevel: '',
      interests: ['Tecnologia'],
      avatarUrl: '',
      avatarBackgroundColor: '#FF2196F3',
    });

    await expect(validate(dto)).resolves.toHaveLength(4);
  });
});
