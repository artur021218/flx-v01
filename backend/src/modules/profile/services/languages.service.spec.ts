import { LanguagesService } from './languages.service';
import { LanguagesRepository } from '../repositories/languages.repository';

describe('LanguagesService', () => {
  const pt = { id: 'l2', code: 'pt', name: 'Portuguese', nativeName: 'Português' };
  const de = { id: 'l1', code: 'de', name: 'German', nativeName: 'Deutsch' };
  const stdPt = {
    id: 'v1',
    languageId: 'l2',
    code: 'pt-STD',
    name: 'Portuguese Standard',
    nativeName: 'Português Padrão',
    isActive: true,
    isDefault: true,
  };
  const brPt = {
    id: 'v2',
    languageId: 'l2',
    code: 'pt-BR',
    name: 'Brazil',
    nativeName: 'Brasil',
    isActive: true,
    isDefault: false,
  };

  function setup() {
    const repository = {
      findByCodeOrName: jest.fn(async (value: string) => {
        if (value === 'pt' || value === 'Português') return pt;
        if (value === 'de') return de;
        return null;
      }),
      findVariant: jest.fn(async (_languageId: string, code: string) => {
        if (code === 'pt-STD') return stdPt;
        if (code === 'pt-BR') return brPt;
        return null;
      }),
      findDefaultVariant: jest.fn(async (languageId: string) =>
        languageId === 'l2' ? stdPt : null,
      ),
    } as unknown as jest.Mocked<LanguagesRepository>;

    return { repository, service: new LanguagesService(repository) };
  }

  it('resolveVariant falls back to default variant when absent (old user compat)', async () => {
    const { service } = setup();

    await expect(service.resolveVariant('Português', null)).resolves.toBe(
      'pt-STD',
    );
  });

  it('preserves an explicit variant that belongs to the language', async () => {
    const { service } = setup();

    await expect(service.resolveVariant('pt', 'pt-BR')).resolves.toBe('pt-BR');
  });

  it('rejects a language that does not exist in the catalog', async () => {
    const { service } = setup();

    await expect(service.validateAndResolve('Klingon', null)).resolves.toBeNull();
  });

  it('resolves language by display name and validates variant against catalog', async () => {
    const { service } = setup();

    await expect(
      service.validateAndResolve('Português', 'pt-STD'),
    ).resolves.toEqual({ language: 'pt', variant: 'pt-STD' });
  });
});