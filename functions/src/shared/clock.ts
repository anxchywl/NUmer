// tests replace now to move day keys and windows
export const clock = {
  now: (): number => Date.now(),
};

export function utcDayKey(ms: number): string {
  return new Date(ms).toISOString().slice(0, 10).replace(/-/g, '');
}
