// needs GOOGLE_APPLICATION_CREDENTIALS, lists failed account events and changes nothing without --apply
const { parseArgs } = require('node:util');
const admin = require('firebase-admin');

const usage = 'Usage: GCLOUD_PROJECT=<project id> node scripts/requeue_account_events.js [--id <event id>] [--limit <n>] [--apply]';

function failedModules(event) {
  return Object.entries(event.deliveries ?? {})
    .filter(([, delivery]) => delivery?.status === 'failed')
    .map(([module]) => module);
}

// only failed targets are cleared, so a module that already has the event is not sent it again
function requeueUpdate(event, now) {
  const { FieldValue, Timestamp } = admin.firestore;
  const update = { status: 'pending', requeuedAt: Timestamp.fromDate(now), nextAttemptAt: Timestamp.fromDate(now) };
  for (const module of failedModules(event)) {
    update[`deliveries.${module}`] = FieldValue.delete();
  }
  return update;
}

async function failedEvents(db, id, limit) {
  const events = db.collection('accountEvents');
  if (!id) return (await events.where('status', '==', 'failed').limit(limit).get()).docs;
  const event = await events.doc(id).get();
  return event.exists && event.get('status') === 'failed' ? [event] : [];
}

async function requeueFailed(db, { apply = false, id, limit = 100, now = new Date() } = {}) {
  const events = await failedEvents(db, id, limit);
  for (const event of events) {
    console.log(`${event.id} failed for ${failedModules(event.data()).join(',') || 'no module'}`);
    if (apply) await event.ref.update(requeueUpdate(event.data(), now));
  }
  console.log(`${apply ? 'requeued' : 'would requeue'} ${events.length}`);
  return events.map((event) => event.id);
}

async function main() {
  const { values } = parseArgs({
    options: {
      id: { type: 'string' },
      limit: { type: 'string', default: '100' },
      apply: { type: 'boolean', default: false },
    },
  });
  const limit = Number(values.limit);
  const projectId = process.env.GCLOUD_PROJECT;
  if (!projectId || !Number.isInteger(limit) || limit < 1) {
    console.error(usage);
    process.exit(1);
  }
  const emulator = process.env.FIRESTORE_EMULATOR_HOST;
  console.log(emulator ? `target=emulator ${emulator} project=${projectId}` : `target=project ${projectId}`);
  if (!values.apply) console.log('Dry run, add --apply to requeue.');
  admin.initializeApp({ projectId });
  await requeueFailed(admin.firestore(), { apply: values.apply, id: values.id, limit });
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

module.exports = { requeueFailed };
