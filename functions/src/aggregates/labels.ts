import { DocumentData } from 'firebase-admin/firestore';

export const MAX_COURSE_NAME = 100;

export interface CourseLabel {
  name: string;
  colorValue: number;
}

export type StoredLabels = Record<string, { n: string; k: number }>;

// code points, so a cut never leaves half of a surrogate pair
export function cutName(value: unknown): string {
  if (typeof value !== 'string') return '';
  return Array.from(value).slice(0, MAX_COURSE_NAME).join('');
}

export function labelOf(data: DocumentData | undefined): CourseLabel | null {
  if (!data || data.deleted === true || data.hiddenFromLeaderboard === true) return null;
  const color = Number(data.colorValue);
  return { name: cutName(data.name), colorValue: Number.isFinite(color) ? color : 0 };
}

export function labelsOfCourses(docs: { id: string; data: () => DocumentData }[]): Map<string, CourseLabel> {
  const labels = new Map<string, CourseLabel>();
  for (const doc of docs) {
    const label = labelOf(doc.data());
    if (label) labels.set(doc.id, label);
  }
  return labels;
}

export function storeLabels(labels: ReadonlyMap<string, CourseLabel>): StoredLabels {
  const stored: StoredLabels = {};
  for (const [id, label] of labels) stored[id] = { n: label.name, k: label.colorValue };
  return stored;
}

export function loadLabels(stored: StoredLabels): Map<string, CourseLabel> {
  const labels = new Map<string, CourseLabel>();
  for (const [id, entry] of Object.entries(stored)) labels.set(id, { name: entry.n, colorValue: entry.k });
  return labels;
}

export function withLabel(stored: StoredLabels, courseId: string, label: CourseLabel | null) {
  const current = stored[courseId];
  const same = label === null
    ? current === undefined
    : current !== undefined && current.n === label.name && current.k === label.colorValue;
  if (same) return { labels: stored, changed: false };
  const labels = { ...stored };
  if (label) {
    labels[courseId] = { n: label.name, k: label.colorValue };
  } else {
    delete labels[courseId];
  }
  return { labels, changed: true };
}

export function aggregateFieldsChanged(before: DocumentData | undefined, after: DocumentData | undefined): boolean {
  if (!before || !after) return true;
  return (before.hiddenFromLeaderboard === true) !== (after.hiddenFromLeaderboard === true) ||
    (before.deleted === true) !== (after.deleted === true) ||
    before.name !== after.name ||
    before.colorValue !== after.colorValue;
}
