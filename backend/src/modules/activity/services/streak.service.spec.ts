import {
  uniqueCalendarDays,
  calculateCurrentStreak,
  calculateLongestStreak,
} from './streak.service';

function day(
  year: number,
  month: number,
  dayOfMonth: number,
  hour = 0,
  minute = 0,
): Date {
  return new Date(year, month - 1, dayOfMonth, hour, minute);
}

describe('Streak (pure domain) - B2-20', () => {
  describe('calculateCurrentStreak', () => {
    it('Caso 1: hoje concluído -> 1', () => {
      const now = day(2026, 8, 22);
      const dates = uniqueCalendarDays([now]);
      expect(calculateCurrentStreak(dates, now)).toBe(1);
    });

    it('Caso 2: ontem + hoje -> 2', () => {
      const now = day(2026, 8, 22);
      const dates = uniqueCalendarDays([day(2026, 8, 21), day(2026, 8, 22)]);
      expect(calculateCurrentStreak(dates, now)).toBe(2);
    });

    it('Caso 3: 3 dias consecutivos -> 3', () => {
      const now = day(2026, 8, 22);
      const dates = uniqueCalendarDays([
        day(2026, 8, 20),
        day(2026, 8, 21),
        day(2026, 8, 22),
      ]);
      expect(calculateCurrentStreak(dates, now)).toBe(3);
    });

    it('Caso 4: hoje + 2 dias atrás, sem ontem -> 1', () => {
      const now = day(2026, 8, 22);
      const dates = uniqueCalendarDays([day(2026, 8, 20), day(2026, 8, 22)]);
      expect(calculateCurrentStreak(dates, now)).toBe(1);
    });

    it('Caso 5: duas sessões no mesmo dia → não aumenta streak', () => {
      const now = day(2026, 8, 22);
      const dates = uniqueCalendarDays([
        day(2026, 8, 22, 10, 5),
        day(2026, 8, 22, 20, 5),
      ]);
      expect(dates.length).toBe(1);
      expect(calculateCurrentStreak(dates, now)).toBe(1);
    });

    it('sem histórico -> 0', () => {
      expect(calculateCurrentStreak([], day(2026, 8, 22))).toBe(0);
    });

    it('último estudo distante (semana passada) -> 0', () => {
      const now = day(2026, 8, 22);
      const dates = uniqueCalendarDays([day(2026, 8, 10)]);
      expect(calculateCurrentStreak(dates, now)).toBe(0);
    });
  });

  describe('calculateLongestStreak', () => {
    it('retorna maior sequência contínua', () => {
      const dates = uniqueCalendarDays([
        day(2026, 8, 10),
        day(2026, 8, 11),
        day(2026, 8, 13),
        day(2026, 8, 14),
        day(2026, 8, 15),
        day(2026, 8, 16),
      ]);
      expect(calculateLongestStreak(dates)).toBe(4);
    });

    it('sem histórico -> 0', () => {
      expect(calculateLongestStreak([])).toBe(0);
    });
  });

  describe('uniqueCalendarDays', () => {
    it('agrupa múltiplas sessões do mesmo dia em um único dia', () => {
      const dates = uniqueCalendarDays([
        new Date(2026, 7, 21, 10, 5, 0),
        new Date(2026, 7, 21, 20, 30, 0),
      ]);
      expect(dates.length).toBe(1);
      expect(dates[0].getDate()).toBe(21);
    });
  });
});
