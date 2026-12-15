import {
  ValidatorConstraint,
  ValidatorConstraintInterface,
} from 'class-validator';

const DATE_PATTERN = /^(\d{4})-(\d{2})-(\d{2})$/;

/**
 * Valida `birthday` (YYYY-MM-DD):
 *  - data real no calendário (rejeita ex.: 2015-02-30);
 *  - não pode ser futura;
 *  - idade entre 5 e 99 anos (cálculo exato por ano/mês/dia).
 */
@ValidatorConstraint({ name: 'isValidBirthday', async: false })
export class IsValidBirthday implements ValidatorConstraintInterface {
  validate(value: unknown): boolean {
    if (typeof value !== 'string') return false;

    const match = DATE_PATTERN.exec(value);
    if (!match) return false;

    const year = Number(match[1]);
    const month = Number(match[2]);
    const day = Number(match[3]);

    const date = new Date(Date.UTC(year, month - 1, day));
    if (
      date.getUTCFullYear() !== year ||
      date.getUTCMonth() !== month - 1 ||
      date.getUTCDate() !== day
    ) {
      return false;
    }

    const now = new Date();
    const todayUtc = Date.UTC(
      now.getFullYear(),
      now.getMonth(),
      now.getDate(),
    );
    if (date.getTime() > todayUtc) return false;

    let age = now.getFullYear() - year;
    const notYetHadBirthdayThisYear =
      now.getMonth() + 1 < month ||
      (now.getMonth() + 1 === month && now.getDate() < day);
    if (notYetHadBirthdayThisYear) age -= 1;

    return age >= 5 && age < 100;
  }

  defaultMessage(): string {
    return 'birthday must be a real date with age between 5 and 99 years';
  }
}