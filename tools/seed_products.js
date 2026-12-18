// Uploads ../sample_products.json into Firestore: products/{id}
// Usage (from the tools folder):
//   1. Put your service account key here as serviceAccountKey.json
//      (Firebase Console > Project settings > Service accounts > Generate new private key)
//   2. npm install
//   3. npm run seed
// NEVER commit serviceAccountKey.json to Git or share it.
const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');

const keyPath = path.join(__dirname, 'serviceAccountKey.json');
if (!fs.existsSync(keyPath)) {
  console.error('Missing tools/serviceAccountKey.json - see the comments at the top of this file.');
  process.exit(1);
}
admin.initializeApp({ credential: admin.credential.cert(require(keyPath)) });
const db = admin.firestore();

const products = JSON.parse(
  fs.readFileSync(path.join(__dirname, '..', 'sample_products.json'), 'utf8')
);

(async () => {
  const batch = db.batch();
  for (const p of products) {
    const { id, ...data } = p; // the id becomes the document ID
    data.price = Number(data.price);
    data.stock = Number(data.stock);
    batch.set(db.collection('products').doc(id), data);
  }
  await batch.commit();
  console.log(`Uploaded ${products.length} products to Firestore.`);
})().catch((e) => { console.error(e); process.exit(1); });
