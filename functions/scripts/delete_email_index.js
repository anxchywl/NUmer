// needs GOOGLE_APPLICATION_CREDENTIALS, only counts unless --apply, run it after the rules close email_index
const { parseArgs } = require('node:util');
const admin = require('firebase-admin');

const usage = 'Usage: GCLOUD_PROJECT=<project id> node scripts/delete_email_index.js [--dry-run | --apply]';

// a batch takes at most 500 writes
const pageSize = 400;

async function deleteEmailIndex(db, { apply }) {
  const query = db.collection('email_index')
    .orderBy(admin.firestore.FieldPath.documentId())
    .select()
    .limit(pageSize);
  let page = await query.get();
  let documents = 0;

  while (!page.empty) {
    if (apply) {
      const batch = db.batch();
      page.docs.forEach((doc) => batch.delete(doc.ref));
      await batch.commit();
    }
    documents += page.size;
    page = await query.startAfter(page.docs[page.size - 1]).get();
  }
  return documents;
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

  // ids are email addresses, so only the count is printed
  const documents = await deleteEmailIndex(db ?? admin.firestore(), options);
  console.log(`${options.apply ? 'deleted' : 'would delete'} documents=${documents}`);
  if (!options.apply) console.log('Dry run, nothing changed. Add --apply to delete.');
  return documents;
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
