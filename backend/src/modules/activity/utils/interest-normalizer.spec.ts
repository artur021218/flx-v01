import {
  normalizeInterest,
  resolveInterestDomains,
} from './interest-normalizer';

describe('normalizeInterest (content domain canónico)', () => {
  it('mapea "Esportes" (label onboarding) -> sports', () => {
    expect(normalizeInterest('Esportes')).toBe('sports');
  });

  it('mapea "Sports" (variante EN) -> sports, insensible a maiúsculas', () => {
    expect(normalizeInterest('Sports')).toBe('sports');
    expect(normalizeInterest('ESPORTES')).toBe('sports');
  });

  it('normaliza espaço ao redor e conserva acentos del mapa', () => {
    expect(normalizeInterest('  Ciência  ')).toBe('science');
    expect(normalizeInterest('Negócios')).toBe('business');
    expect(normalizeInterest('Saúde')).toBe('health');
  });

  it('retorna null para valores no map / vazíos / não-string', () => {
    expect(normalizeInterest('Astronomia')).toBeNull();
    expect(normalizeInterest('')).toBeNull();
    expect(normalizeInterest('   ')).toBeNull();
  });
});

describe('resolveInterestDomains (perfil -> array de domains)', () => {
  it('converte array, elimina duplicados e preserva orden', () => {
    expect(
      resolveInterestDomains(['Esportes', 'Tecnologia', 'Esportes']),
    ).toEqual(['sports', 'technology']);
  });

  it('retorna null para null / non-array / array vazio', () => {
    expect(resolveInterestDomains(null)).toBeNull();
    expect(resolveInterestDomains(undefined)).toBeNull();
    expect(resolveInterestDomains('Esportes')).toBeNull();
    expect(resolveInterestDomains([])).toBeNull();
  });

  it('retorna null cuando ningún interés es reconocido', () => {
    expect(resolveInterestDomains(['Astronomia', 'Criptografía'])).toBeNull();
  });
});