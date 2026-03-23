import * as admin from 'firebase-admin';
import * as fs from 'fs';
import * as path from 'path';

let firebaseApp: admin.app.App;

export function getFirebaseApp(): admin.app.App {
  if (firebaseApp) {
    return firebaseApp;
  }

  let serviceAccount: admin.ServiceAccount;

  // Option 1: Base64-encoded JSON (for cloud deployments like Render)
  const base64 = process.env.FIREBASE_SERVICE_ACCOUNT_BASE64;
  if (base64) {
    serviceAccount = JSON.parse(Buffer.from(base64, 'base64').toString('utf8'));
  } else {
    // Option 2: File path (for local development)
    const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;
    if (!serviceAccountPath) {
      throw new Error(
        'Set FIREBASE_SERVICE_ACCOUNT_BASE64 or FIREBASE_SERVICE_ACCOUNT_PATH',
      );
    }
    const resolvedPath = path.resolve(serviceAccountPath);
    serviceAccount = JSON.parse(fs.readFileSync(resolvedPath, 'utf8'));
  }

  firebaseApp = admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });

  return firebaseApp;
}
