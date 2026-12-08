const { applicationDefault, initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');

async function main() {
  const uids = process.argv.slice(2);
  if (uids.length === 0) {
    throw new Error('Pass the Firebase UIDs to grant access to.');
  }
  const credentials = applicationDefault();
  const app = initializeApp({
    credential: credentials,
    projectId: 'eventful-app-labkpp',
  });
  const auth = getAuth(app);
  for (const uid of uids) {
    const user = await auth.getUser(uid);
    await auth.setCustomUserClaims(uid, { ...user.customClaims, role: 'authenticated' });
    console.log(`Storage role granted to ${uid}`);
  }
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
