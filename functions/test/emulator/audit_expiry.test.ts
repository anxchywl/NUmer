import { execFileSync } from 'child_process';
import { Timestamp } from 'firebase-admin/firestore';
import { db } from '../../src/shared/admin';

const { setAuditExpiry } = require('../../scripts/set_audit_expiry') as {
  setAuditExpiry: (db: unknown, options?: { apply?: boolean; now?: Date }) => Promise<Record<string, number>>;
};

const dayMs = 24 * 3600 * 1000;
const events = db.collection('accountEvents');
const audit = db.collection('roleAudit');
const time = (iso: string) => Timestamp.fromDate(new Date(iso));
const first = time('2026-01-01T00:00:00Z');
const last = time('2026-01-03T00:00:00Z');

const expiryOf = async (path: string) => (await db.doc(path).get()).get('expiresAt')?.toMillis();

describe('set_audit_expiry', () => {
  beforeEach(async () => {
    jest.spyOn(console, 'log').mockImplementation(() => undefined);
    await db.recursiveDelete(events);
    await db.recursiveDelete(audit);
    await events.doc('delivered').set({
      status: 'delivered',
      deliveries: { muto: { lastAttemptAt: first }, clavis: { lastAttemptAt: last } },
    });
    for (const status of ['pending', 'failed', 'unrouted']) {
      await events.doc(status).set({ status, deliveries: { muto: { lastAttemptAt: first } } });
    }
    await audit.doc('old').set({ at: first });
    await audit.doc('kept').set({ at: first, expiresAt: last });
  });

  afterEach(() => jest.restoreAllMocks());

  it('only counts without apply', async () => {
    await expect(setAuditExpiry(db)).resolves.toEqual({ accountEvents: 1, roleAudit: 1 });

    expect(await expiryOf('accountEvents/delivered')).toBeUndefined();
    expect(await expiryOf('roleAudit/old')).toBeUndefined();
  });

  it('counts from the last delivery and from the entry time', async () => {
    await setAuditExpiry(db, { apply: true });

    expect(await expiryOf('accountEvents/delivered')).toBe(last.toMillis() + 90 * dayMs);
    expect(await expiryOf('roleAudit/old')).toBe(first.toMillis() + 365 * dayMs);
    expect(await expiryOf('roleAudit/kept')).toBe(last.toMillis());
    for (const status of ['pending', 'failed', 'unrouted']) {
      expect(await expiryOf(`accountEvents/${status}`)).toBeUndefined();
    }
    await expect(setAuditExpiry(db, { apply: true })).resolves.toEqual({ accountEvents: 0, roleAudit: 0 });
  });

  it('starts the period now for a record without a time', async () => {
    await events.doc('bare').set({ status: 'delivered' });
    const now = new Date('2026-06-01T00:00:00Z');

    await setAuditExpiry(db, { apply: true, now });

    expect(await expiryOf('accountEvents/bare')).toBe(now.getTime() + 90 * dayMs);
  });

  it('reaches every page', async () => {
    const writer = db.bulkWriter();
    for (let i = 0; i < 650; i += 1) writer.set(audit.doc(`entry-${i}`), { at: first });
    await writer.close();

    await expect(setAuditExpiry(db, { apply: true })).resolves.toMatchObject({ roleAudit: 651 });
    await expect(setAuditExpiry(db)).resolves.toMatchObject({ roleAudit: 0 });
  });

  it('prints its target, refuses to run without one and defaults to a dry run', () => {
    const run = (env: NodeJS.ProcessEnv) =>
      execFileSync('node', ['scripts/set_audit_expiry.js'], { env, stdio: 'pipe' }).toString();

    expect(() => run({ ...process.env, GCLOUD_PROJECT: '' })).toThrow('Usage: GCLOUD_PROJECT');
    const output = run({ ...process.env, GCLOUD_PROJECT: 'demo-numer' });
    expect(output).toMatch(/^target=emulator \S+ project=demo-numer\nDry run/);
    expect(output).toContain('roleAudit: would set expiresAt on 1');
  });
});
