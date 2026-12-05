// needs GOOGLE_APPLICATION_CREDENTIALS
const { parseArgs } = require('node:util');
const admin = require('firebase-admin');

const modules = ['clavis', 'events', 'muto'];
const usage = 'Usage: node scripts/deletion_drill.js --uid <uid>';

let failed = false;

function ok(what) {
  console.log(`ok ${what}`);
}

function left(what) {
  failed = true;
  console.log(`LEFT ${what}`);
}

function check(isGone, what) {
  if (isGone) ok(what);
  else left(what);
}

async function checkAuthUser(uid) {
  try {
    await admin.auth().getUser(uid);
  } catch (err) {
    if (err.code !== 'auth/user-not-found') throw err;
    ok('auth user');
    return;
  }
  left('auth user');
}

async function checkDocument(ref) {
  check(!(await ref.get()).exists, ref.path);
}

// listDocuments also returns missing documents that still hold nested collections
async function checkUserTree(db, uid) {
  const userRef = db.collection('users').doc(uid);
  await checkDocument(userRef);
  let clean = true;
  for (const collection of await userRef.listCollections()) {
    const count = (await collection.listDocuments()).length;
    if (count === 0) continue;
    clean = false;
    left(`${collection.path}: ${count}`);
  }
  if (clean) ok(`users/${uid} subcollections`);
}

async function checkQuery(query, what) {
  const { count } = (await query.count().get()).data();
  check(count === 0, count === 0 ? what : `${what}: ${count}`);
}

async function checkTopLevel(db, uid) {
  await checkDocument(db.collection('publicProfiles').doc(uid));
  await checkDocument(db.collection('groupIndex').doc(uid));
  await checkDocument(db.collection('authCodes').doc(`verify_${uid}`));
  const nudges = db.collection('nudges');
  await checkQuery(nudges.where('senderId', '==', uid), 'nudges by senderId');
  await checkQuery(nudges.where('receiverId', '==', uid), 'nudges by receiverId');
  await checkQuery(db.collection('email_index').where('uid', '==', uid), 'email_index by uid');
  await checkQuery(db.collection('groups').where('createdBy', '==', uid), 'groups by createdBy');
}

// without the marker the former groups are unknown, so that must never read as clean
async function checkGroups(db, uid) {
  const marker = await db.collection('deletedUsers').doc(uid).get();
  if (!marker.exists) {
    left('purge marker missing, former groups not checked');
    return;
  }
  const status = marker.get('status');
  check(status === 'done', `purge marker status ${status}`);
  const groupIds = marker.get('groupIds') ?? [];
  for (const groupId of groupIds) {
    const group = db.collection('groups').doc(groupId);
    await checkDocument(group.collection('members').doc(uid));
    await checkDocument(group.collection('aggregates').doc(uid));
  }
  console.log(`former groups checked: ${groupIds.length}`);
}

async function reportEvent(db, uid) {
  const event = await db.collection('accountEvents').doc(`deleted_${uid}`).get();
  if (!event.exists) {
    failed = true;
    console.log('account event: missing');
    return;
  }
  console.log(`account event: ${event.get('status')}`);
  for (const module of modules) {
    const delivery = event.get(`deliveries.${module}`);
    if (delivery?.status !== 'delivered') failed = true;
    console.log(
      delivery
        ? `${module}: ${delivery.status}, attempts ${delivery.attempts}, last HTTP ${delivery.lastHttpStatus}`
        : `${module}: no delivery`,
    );
  }
}

function refuse(reason) {
  console.error(usage);
  console.error(reason);
  process.exit(2);
}

function parseUid() {
  try {
    return parseArgs({ options: { uid: { type: 'string' } } }).values.uid ?? '';
  } catch (err) {
    if (!err.code?.startsWith('ERR_PARSE_ARGS_')) throw err;
    return refuse(err.message);
  }
}

function targetOf(variable) {
  return process.env[variable] ? 'emulator' : 'live';
}

// read first, so a refused credential fails before any check line
async function reportTarget(db, uid) {
  await db.collection('deletedUsers').doc(uid).get();
  console.log(
    `project ${db.projectId}, firestore ${targetOf('FIRESTORE_EMULATOR_HOST')}, auth ${targetOf('FIREBASE_AUTH_EMULATOR_HOST')}`,
  );
}

(async function main() {
  const uid = parseUid();
  if (!/^[A-Za-z0-9]{1,128}$/.test(uid)) refuse('The uid is 1 to 128 letters and digits.');

  const projectId = process.env.GCLOUD_PROJECT;
  if (!projectId) refuse('Set GCLOUD_PROJECT to the target project id.');

  admin.initializeApp({ projectId });
  const db = admin.firestore();
  await reportTarget(db, uid);
  await checkAuthUser(uid);
  await checkUserTree(db, uid);
  await checkTopLevel(db, uid);
  await checkGroups(db, uid);
  await reportEvent(db, uid);
  process.exitCode = failed ? 1 : 0;
})();
