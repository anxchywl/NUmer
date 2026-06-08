// needs GOOGLE_APPLICATION_CREDENTIALS, sets the missing expiresAt of delivered account events
// and role audit entries, and changes nothing without --apply
const { parseArgs } = require('node:util');
const admin = require('firebase-admin');

const usage = 'Usage: GCLOUD_PROJECT=<project id> node scripts/set_audit_expiry.js [--apply]';
const dayMs = 24 * 3600 * 1000;
const pageSize = 300;

// an event counts from its last successful post, which is when the last module received it
function deliveredAt(event) {
  const times = Object.values(event.deliveries ?? {})
    .map((delivery) => delivery?.lastAttemptAt?.toMillis())
    .filter((millis) => millis !== undefined);
  return times.length > 0 ? Math.max(...times) : undefined;
}

const targets = [
  {
    name: 'accountEvents',
    // pending, failed and unrouted events must stay until they are delivered
    query: (db) => db.collection('accountEvents').where('status', '==', 'delivered'),
    since: deliveredAt,
    ttlMs: 90 * dayMs,
  },
  {
    name: 'roleAudit',
    query: (db) => db.collection('roleAudit'),
    since: (entry) => entry.at?.toMillis(),
    ttlMs: 365 * dayMs,
  },
];

async function setMissing(db, { name, query, since, ttlMs }, apply, now) {
  const ordered = query(db).orderBy(admin.firestore.FieldPath.documentId()).limit(pageSize);
  let page = await ordered.get();
  let count = 0;
  while (!page.empty) {
    const missing = page.docs.filter((doc) => doc.get('expiresAt') === undefined);
    count += missing.length;
    if (apply && missing.length > 0) {
      const batch = db.batch();
      for (const doc of missing) {
        // a record without a time starts its period now
        const from = since(doc.data()) ?? now.getTime();
        batch.update(doc.ref, { expiresAt: admin.firestore.Timestamp.fromMillis(from + ttlMs) });
      }
      await batch.commit();
    }
    page = await ordered.startAfter(page.docs[page.docs.length - 1]).get();
  }
  console.log(`${name}: ${apply ? 'set' : 'would set'} expiresAt on ${count}`);
  return count;
}

async function setAuditExpiry(db, { apply = false, now = new Date() } = {}) {
  const counts = {};
  for (const target of targets) {
    counts[target.name] = await setMissing(db, target, apply, now);
  }
  return counts;
}

async function main() {
  const { values } = parseArgs({ options: { apply: { type: 'boolean', default: false } } });
  const projectId = process.env.GCLOUD_PROJECT;
  if (!projectId) {
    console.error(usage);
    process.exit(1);
  }
  const emulator = process.env.FIRESTORE_EMULATOR_HOST;
  console.log(emulator ? `target=emulator ${emulator} project=${projectId}` : `target=project ${projectId}`);
  if (!values.apply) console.log('Dry run, add --apply to write.');
  admin.initializeApp({ projectId });
  await setAuditExpiry(admin.firestore(), { apply: values.apply });
}

if (require.main === module) {
  main().then(
    () => process.exit(0),
    (err) => {
      console.error(err);
      process.exit(1);
    },
  );
}

module.exports = { setAuditExpiry };
