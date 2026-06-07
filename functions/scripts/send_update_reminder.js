// needs GOOGLE_APPLICATION_CREDENTIALS, sends nothing and writes nothing without --apply
const { parseArgs } = require('node:util');
const admin = require('firebase-admin');

const usage = 'Usage: GCLOUD_PROJECT=<project id> node scripts/send_update_reminder.js --min-build <n> [--dry-run | --apply]';

const pageSize = 200;
const parallelUsers = 10;
// the most one multicast call accepts
const tokenLimit = 500;
const notFoundCode = 5;
// the codes sendNudge treats as a dead token
const deadTokenCodes = [
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
];

const messages = {
  en: {
    title: 'Update NUmer',
    body: 'Install the latest version to keep groups and sync working.',
  },
  ru: {
    title: 'Обновите NUmer',
    body: 'Установите последнюю версию, чтобы группы и синхронизация продолжали работать.',
  },
  kk: {
    title: 'NUmer қолданбасын жаңартыңыз',
    body: 'Топтар мен синхрондау жұмыс істеуі үшін соңғы нұсқаны орнатыңыз.',
  },
};

// the same choice of language as sendNudge
function languageOf(user) {
  const raw = String(user.language || user.locale || user.languageCode || 'en').toLowerCase();
  if (raw.startsWith('ru')) return 'ru';
  if (raw.startsWith('kk') || raw.startsWith('kz') || raw.startsWith('kaz')) return 'kk';
  return 'en';
}

// a missing build means a version too old to record one
function atLeast(value, minBuild) {
  return typeof value === 'number' && value >= minBuild;
}

function needsReminder(user, minBuild) {
  return !atLeast(user.appBuild, minBuild) && !atLeast(user.updateReminderBuild, minBuild);
}

function chunks(items, size) {
  const result = [];
  for (let i = 0; i < items.length; i += size) result.push(items.slice(i, i + size));
  return result;
}

// each token with the documents that hold it
async function tokensOf(user) {
  const stored = await user.ref.collection('fcmTokens').get();
  const tokens = new Map();
  for (const doc of stored.docs) {
    const token = doc.get('token') ?? doc.id;
    if (typeof token !== 'string' || token.trim().length === 0) continue;
    tokens.set(token, [...(tokens.get(token) ?? []), doc.ref]);
  }
  return tokens;
}

function outcomeOf(response) {
  if (response.success) return 'delivered';
  return deadTokenCodes.includes(response.error?.code) ? 'dead' : 'failed';
}

async function deliver(messaging, tokens, notification) {
  const outcomes = new Map();
  for (const batch of chunks(tokens, tokenLimit)) {
    const { responses } = await messaging.sendEachForMulticast({ tokens: batch, notification });
    responses.forEach((response, index) => outcomes.set(batch[index], outcomeOf(response)));
  }
  return outcomes;
}

// update fails on a missing document, so an account deleted meanwhile is not written back
async function markReminded(user, minBuild) {
  try {
    await user.ref.update({ updateReminderBuild: minBuild });
  } catch (err) {
    if (err.code !== notFoundCode) throw err;
  }
}

async function remindUser(user, run) {
  const stored = await tokensOf(user);
  const tokens = [...stored.keys()].filter((token) => !run.currentTokens.has(token));
  if (tokens.length === 0) {
    run.counts.withoutToken += 1;
    return;
  }
  // a device registered to several accounts gets one push, claimed before the next await
  const fresh = tokens.filter((token) => !run.deliveries.has(token));
  run.counts.tokens += fresh.length;
  if (!run.apply) {
    fresh.forEach((token) => run.deliveries.set(token, null));
    run.counts.users += 1;
    return;
  }
  const sending = fresh.length > 0
    ? deliver(run.messaging, fresh, messages[languageOf(user.data())])
    : Promise.resolve(new Map());
  for (const token of fresh) {
    run.deliveries.set(token, sending.then((outcomes) => outcomes.get(token)));
  }
  const outcomes = await Promise.all(tokens.map((token) => run.deliveries.get(token)));
  const dead = tokens.filter((_token, index) => outcomes[index] === 'dead');
  await Promise.all(dead.flatMap((token) => stored.get(token)).map((ref) => ref.delete()));
  if (outcomes.includes('delivered')) {
    await markReminded(user, run.minBuild);
    run.counts.users += 1;
  } else if (dead.length === tokens.length) {
    run.counts.withoutToken += 1;
  } else {
    run.counts.failed += 1;
  }
}

// stopping here would leave the users already sent to in this group unmarked, so a rerun repeats them
async function remindOrCount(user, run) {
  try {
    await remindUser(user, run);
  } catch (err) {
    run.counts.failed += 1;
    console.error(`one user failed: ${err.code ?? err.name}`);
  }
}

// a device an up to date account uses needs no reminder, whoever else it is registered to
async function tokensOfCurrentUsers(db, minBuild) {
  const query = db.collection('users')
    .where('appBuild', '>=', minBuild)
    .select('appBuild')
    .limit(pageSize);
  const tokens = new Set();
  let page = await query.get();
  while (!page.empty) {
    for (const group of chunks(page.docs, parallelUsers)) {
      const stored = await Promise.all(group.map(tokensOf));
      stored.forEach((found) => found.forEach((_refs, token) => tokens.add(token)));
    }
    page = await query.startAfter(page.docs[page.size - 1]).get();
  }
  return tokens;
}

async function withoutDeleted(db, users) {
  if (users.length === 0) return [];
  const markers = await db.getAll(...users.map((user) => db.collection('deletedUsers').doc(user.id)));
  return users.filter((_user, index) => !markers[index].exists);
}

async function remindOutdated(db, messaging, { minBuild, apply }) {
  const query = db.collection('users')
    .orderBy(admin.firestore.FieldPath.documentId())
    .select('appBuild', 'updateReminderBuild', 'language', 'locale', 'languageCode')
    .limit(pageSize);
  const run = {
    messaging,
    minBuild,
    apply,
    currentTokens: await tokensOfCurrentUsers(db, minBuild),
    deliveries: new Map(),
    counts: { users: 0, tokens: 0, withoutToken: 0, failed: 0 },
  };

  let page = await query.get();
  while (!page.empty) {
    const outdated = page.docs.filter((user) => needsReminder(user.data(), minBuild));
    for (const group of chunks(await withoutDeleted(db, outdated), parallelUsers)) {
      await Promise.all(group.map((user) => remindOrCount(user, run)));
    }
    page = await query.startAfter(page.docs[page.size - 1]).get();
  }
  return run.counts;
}

function parse(args) {
  const { values } = parseArgs({
    args,
    options: {
      'min-build': { type: 'string' },
      'dry-run': { type: 'boolean', default: false },
      apply: { type: 'boolean', default: false },
    },
  });
  const minBuild = Number(values['min-build']);
  if (!Number.isInteger(minBuild) || minBuild < 1 || (values.apply && values['dry-run'])) {
    throw new Error(usage);
  }
  return { minBuild, apply: values.apply };
}

async function main(args, { db, messaging } = {}) {
  const projectId = process.env.GCLOUD_PROJECT;
  if (!projectId) throw new Error(`Set GCLOUD_PROJECT to the target project id.\n${usage}`);
  const options = parse(args);
  const emulator = process.env.FIRESTORE_EMULATOR_HOST;
  console.log(emulator ? `target=emulator ${emulator} project=${projectId}` : `target=project ${projectId}`);
  // messaging has no emulator, so a send from an emulator run would reach real devices
  if (emulator && options.apply && !messaging) throw new Error('--apply cannot send from an emulator run.');
  if (!db) admin.initializeApp({ projectId });

  const counts = await remindOutdated(db ?? admin.firestore(), messaging ?? (options.apply ? admin.messaging() : null), options);
  console.log(
    `${options.apply ? 'reminded' : 'would remind'} users=${counts.users} tokens=${counts.tokens}`
    + ` without_token=${counts.withoutToken} failed=${counts.failed}`,
  );
  if (!options.apply) console.log('Dry run, nothing sent. Add --apply to send.');
  return counts;
}

if (require.main === module) {
  main(process.argv.slice(2)).then(
    (counts) => process.exit(counts.failed === 0 ? 0 : 1),
    (err) => {
      console.error(err.message);
      process.exit(1);
    },
  );
}

module.exports = { main };
