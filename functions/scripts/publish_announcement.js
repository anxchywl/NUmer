// needs npm run build and GOOGLE_APPLICATION_CREDENTIALS
const { readFileSync } = require('node:fs');
const { parseArgs } = require('node:util');
const admin = require('firebase-admin');
const { announcementId, defaultRequestId, parseAnnouncement, parseRequestId } = require('../lib/feed/announcement_input');

const author = 'owner-script';
const alreadyExists = 6;

(async function main() {
  const { values } = parseArgs({
    options: {
      file: { type: 'string' },
      retract: { type: 'string' },
      'request-id': { type: 'string' },
      'dry-run': { type: 'boolean', default: false },
    },
  });
  if (!values.file === !values.retract) {
    console.error(
      'Usage: node scripts/publish_announcement.js (--file <json> [--request-id <id>] | --retract <id>) [--dry-run]',
    );
    process.exit(1);
  }
  const projectId = process.env.GCLOUD_PROJECT;
  if (!projectId) {
    console.error('Set GCLOUD_PROJECT to the target project id.');
    process.exit(1);
  }
  const emulator = process.env.FIRESTORE_EMULATOR_HOST;
  console.log(emulator ? `target=emulator ${emulator}` : `target=project ${projectId}`);

  const raw = values.file && readFileSync(values.file, 'utf8');
  const input = raw && parseAnnouncement(JSON.parse(raw), Date.now());
  const requestId = raw && parseRequestId(values['request-id'] ?? defaultRequestId(raw));
  console.log(input ? JSON.stringify(input, null, 2) : `retract: ${values.retract}`);
  if (input) console.log(`request id: ${requestId}`);

  if (values['dry-run']) {
    console.log('Dry run, nothing changed.');
    return;
  }
  admin.initializeApp({ projectId });
  const announcements = admin.firestore().collection('announcements');
  const { FieldValue, Timestamp } = admin.firestore;
  if (!input) {
    await announcements.doc(values.retract).update({
      retracted: true,
      retractedAt: FieldValue.serverTimestamp(),
      retractedBy: author,
    });
    console.log(values.retract);
    return;
  }
  const { expiresAt, ...fields } = input;
  const ref = announcements.doc(announcementId(author, requestId));
  try {
    await ref.create({
      ...fields,
      ...(expiresAt !== undefined && { expiresAt: Timestamp.fromMillis(expiresAt) }),
      publishedAt: FieldValue.serverTimestamp(),
      authorUid: author,
      retracted: false,
    });
  } catch (error) {
    if (error.code !== alreadyExists) throw error;
    console.log('Already published with this request id, nothing changed.');
  }
  console.log(ref.id);
})();
