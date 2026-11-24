// needs GOOGLE_APPLICATION_CREDENTIALS, only counts unless --apply; removes what a deleted session
// still carries from older versions, since co-members can read sessions until P5-04c
const { parseArgs } = require('node:util');
const admin = require('firebase-admin');

const usage = 'Usage: GCLOUD_PROJECT=<project id> node scripts/strip_deleted_sessions.js [--dry-run | --apply]';

// the same fields the app drops from a tombstone it writes
const strippedFields = ['courseId', 'startUtc', 'endUtc', 'seconds', 'kind', 'notes', 'createdAt'];
// a batch takes at most 500 writes
const pageSize = 300;

function needsStrip(doc) {
  return strippedFields.some((field) => doc.get(field) !== undefined);
}

async function stripUser(db, userRef, { apply }) {
  const query = userRef.collection('sessions')
    .where('deleted', '==', true)
    .orderBy(admin.firestore.FieldPath.documentId())
    .select(...strippedFields)
    .limit(pageSize);
  let page = await query.get();
  const counts = { tombstones: 0, stripped: 0 };

  while (!page.empty) {
    const found = page.docs.filter(needsStrip);
    if (apply && found.length > 0) {
      const batch = db.batch();
      const removal = Object.fromEntries(
        strippedFields.map((field) => [field, admin.firestore.FieldValue.delete()]),
      );
      // updatedAt stays, so devices do not pull every tombstone again
      found.forEach((doc) => batch.update(doc.ref, removal));
      await batch.commit();
    }
    counts.tombstones += page.size;
    counts.stripped += found.length;
    page = await query.startAfter(page.docs[page.size - 1]).get();
  }
  return counts;
}

// listDocuments also names users whose own document is gone but whose sessions remain
async function stripDeletedSessions(db, options) {
  const users = await db.collection('users').listDocuments();
  const totals = { users: users.length, tombstones: 0, stripped: 0 };
  for (const userRef of users) {
    const counts = await stripUser(db, userRef, options);
    totals.tombstones += counts.tombstones;
    totals.stripped += counts.stripped;
  }
  return totals;
}

function parse(args) {
  const { values } = parseArgs({
    args,
    options: {
      'dry-run': { type: 'boolean', default: false },
      apply: { type: 'boolean', default: false },
    },
  });
  if (values.apply && values['dry-run']) throw new Error(usage);
  return { apply: values.apply };
}

async function main(args, { db } = {}) {
  const projectId = process.env.GCLOUD_PROJECT;
  if (!projectId) throw new Error(`Set GCLOUD_PROJECT to the target project id.\n${usage}`);
  const options = parse(args);
  const emulator = process.env.FIRESTORE_EMULATOR_HOST;
  console.log(emulator ? `target=emulator ${emulator} project=${projectId}` : `target=project ${projectId}`);
  if (!db) admin.initializeApp({ projectId });

  const totals = await stripDeletedSessions(db ?? admin.firestore(), options);
  console.log(
    `users=${totals.users} tombstones=${totals.tombstones} ${options.apply ? 'stripped' : 'would strip'}=${totals.stripped}`,
  );
  if (!options.apply) console.log('Dry run, nothing changed. Add --apply to strip.');
  return totals;
}

if (require.main === module) {
  main(process.argv.slice(2)).then(
    () => process.exit(0),
    (err) => {
      console.error(err.message);
      process.exit(1);
    },
  );
}

module.exports = { main };
