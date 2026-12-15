import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { RegisterDto } from './register.dto';

/**
 * Regras de idade: exatamente 5 e 99 válidos; falham 4, 100 e datas futuras.
 * Gender: aceita male | female | other; rejeita inválidos/vazios/ausentes.
 */
describe('RegisterDto birthday/gender validation', () => {
  const base = {
    email: 'alice@flylang.dev',
    password: 'TestPass123!',
    firstName: 'A',
    lastName: 'B',
  };

  /** Retorna data YYYY-MM-DD = hoje menos `years` anos (com shift opcional de dias). */
  function dateYearsAgo(years: number, dayShift = 0): string {
    const d = new Date();
    d.setHours(12, 0, 0, 0);
    d.setFullYear(d.getFullYear() - years);
    d.setDate(d.getDate() + dayShift);
    const y = d.getFullYear();
    const m = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    return `${y}-${m}-${day}`;
  }

  async function errorsFor(
    overrides: Partial<RegisterDto>,
  ): Promise<string[]> {
    const dto = plainToInstance(RegisterDto, { ...base, ...overrides });
    const errors = await validate(dto);
    return errors.flatMap((e) => Object.values(e.constraints ?? {}));
  }

  describe('birthday', () => {
    it('aceita exatamente 5 anos', async () => {
      const errs = await errorsFor({
        birthday: dateYearsAgo(5),
        gender: 'male',
      });
      expect(errs).toEqual([]);
    });

    it('aceita exatamente 99 anos', async () => {
      const errs = await errorsFor({
        birthday: dateYearsAgo(99),
        gender: 'female',
      });
      expect(errs).toEqual([]);
    });

    it('rejeita 4 anos', async () => {
      const errs = await errorsFor({
        birthday: dateYearsAgo(4),
        gender: 'male',
      });
      expect(errs.some((msg) => msg.includes('birthday'))).toBe(true);
    });

    it('rejeita 100 anos', async () => {
      const errs = await errorsFor({
        birthday: dateYearsAgo(100),
        gender: 'male',
      });
      expect(errs.some((msg) => msg.includes('birthday'))).toBe(true);
    });

    it('rejeita data futura', async () => {
      const errs = await errorsFor({
        birthday: dateYearsAgo(-1),
        gender: 'male',
      });
      expect(errs.some((msg) => msg.includes('birthday'))).toBe(true);
    });

    it('rejeita data inexistente no calendário', async () => {
      const errs = await errorsFor({
        birthday: '2015-02-30',
        gender: 'male',
      });
      expect(errs.some((msg) => msg.includes('birthday'))).toBe(true);
    });

    it('rejeita birthday ausente', async () => {
      const errs = await errorsFor({ gender: 'male' });
      expect(errs.length).toBeGreaterThan(0);
    });
  });

  describe('gender', () => {
    it.each(['male', 'female', 'other'])(
      'aceita gender válido (%s)',
      async (gender) => {
        const errs = await errorsFor({
          birthday: dateYearsAgo(25),
          gender,
        });
        expect(errs).toEqual([]);
      },
    );

    it('rejeita gender inválido', async () => {
      const errs = await errorsFor({
        birthday: dateYearsAgo(25),
        gender: 'robot',
      });
      expect(errs.length).toBeGreaterThan(0);
    });

    it('rejeita gender vazio', async () => {
      const errs = await errorsFor({
        birthday: dateYearsAgo(25),
        gender: '',
      });
      expect(errs.length).toBeGreaterThan(0);
    });

    it('rejeita gender ausente', async () => {
      const errs = await errorsFor({ birthday: dateYearsAgo(25) });
      expect(errs.length).toBeGreaterThan(0);
    });
  });
});