export type Period = { from: string; to: string; kind: 'exams' | 'break' };

// copied once a year from the registrar's room booking calendar
export const periods: Period[] = [
  { from: '2026-10-05', to: '2026-10-11', kind: 'break' },
  { from: '2026-11-30', to: '2026-12-10', kind: 'exams' },
  { from: '2027-03-01', to: '2027-03-08', kind: 'break' },
  { from: '2027-04-26', to: '2027-05-06', kind: 'exams' },
  { from: '2027-07-22', to: '2027-07-23', kind: 'exams' },
];

// the registrar names only the month, so these are wide and end with the last day to add a course
const registrations = [
  { from: '2026-12-22', to: '2027-01-22' },
  { from: '2027-05-01', to: '2027-06-04' },
  { from: '2027-07-15', to: '2027-08-31' },
];

export function isRegistration(day: string): boolean {
  return registrations.some(({ from, to }) => from <= day && day <= to);
}

const examSeasonMs = 28 * 24 * 60 * 60 * 1000;

// the exams after the classes belong to the term, as the app counts them
export function lastDayOf(to: string): string {
  return periods
    .filter(({ kind, from, to: end }) => kind === 'exams' && from > to && Date.parse(end) - Date.parse(to) < examSeasonMs)
    .reduce((last, { to: end }) => (end > last ? end : last), to);
}
