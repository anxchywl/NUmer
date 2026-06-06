// for a rollback of the aggregate triggers, reads every user document and only counts unless --apply

const admin = require('firebase-admin');

const projectId = process.env.GCLOUD_PROJECT;
if (!projectId) {
  console.error('Set GCLOUD_PROJECT to the target project id.');
  process.exit(1);
}

const args = process.argv.slice(2);
if (args.some((arg) => arg !== '--apply')) {
  console.error('Usage: node scripts/delete_course_breakdowns.js [--apply]');
  process.exit(1);
}
const apply = args.includes('--apply');

const emulator = process.env.FIRESTORE_EMULATOR_HOST;
console.log(emulator ? `target=emulator ${emulator}` : `target=project ${projectId}`);

admin.initializeApp({ projectId });
const db = admin.firestore();

// a batch takes at most 500 writes
const PAGE_SIZE = 300;

async function deleteBreakdowns(users) {
  const refs = users.map((user) => user.ref.collection('aggregates').doc('courseBreakdown'));
  const found = (await db.getAll(...refs)).filter((doc) => doc.exists);
  if (!apply || found.length === 0) return found.length;
  const batch = db.batch();
  found.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();
  return found.length;
}

(async function main() {
  const query = db.collection('users')
    .orderBy(admin.firestore.FieldPath.documentId())
    .select()
    .limit(PAGE_SIZE);
  let page = await query.get();
  let users = 0;
  let breakdowns = 0;

  while (!page.empty) {
    breakdowns += await deleteBreakdowns(page.docs);
    users += page.size;
    page = await query.startAfter(page.docs[page.size - 1]).get();
  }

  console.log(`users=${users} ${apply ? 'deleted' : 'found'}=${breakdowns}`);
  if (!apply) console.log('Dry run, nothing changed. Add --apply to delete.');
  process.exit(0);
})();
