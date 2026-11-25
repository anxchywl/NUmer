export type Period = { from: string; to: string; kind: 'exams' | 'break' };

// copied once a year from the registrar's room booking calendar
export const periods: Period[] = [
  { from: '2026-10-05', to: '2026-10-11', kind: 'break' },
  { from: '2026-11-30', to: '2026-12-10', kind: 'exams' },
  { from: '2027-03-01', to: '2027-03-08', kind: 'break' },
  { from: '2027-04-26', to: '2027-05-06', kind: 'exams' },
  { from: '2027-07-22', to: '2027-07-23', kind: 'exams' },
];
