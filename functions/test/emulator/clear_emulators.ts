// suites run one after another in one project, so each starts from empty emulators; the
// project is pinned before a suite's functionsTest() can point the environment elsewhere
const projectId = process.env.GCLOUD_PROJECT ?? 'demo-numer';
process.env.FIREBASE_CONFIG = JSON.stringify({ projectId });

async function clear(host: string | undefined, path: string) {
  if (!host) return;
  const response = await fetch(`http://${host}/emulator/v1/projects/${projectId}/${path}`, { method: 'DELETE' });
  if (!response.ok) throw new Error(`clearing ${path} failed with ${response.status}`);
}

beforeAll(async () => {
  await clear(process.env.FIRESTORE_EMULATOR_HOST, 'databases/(default)/documents');
  await clear(process.env.FIREBASE_AUTH_EMULATOR_HOST, 'accounts');
});
