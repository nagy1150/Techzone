// Deletes the 14 original placeholder products from Firestore.
// Run from the tools folder:  node delete_old_products.js
const admin = require('firebase-admin');
const path = require('path');
admin.initializeApp({ credential: admin.credential.cert(require(path.join(__dirname, 'serviceAccountKey.json'))) });
const db = admin.firestore();
const OLD = ['iphone15','galaxys24','redminote13','macbookair','lenovoloq','ps5','dualsense','logitechmouse','keyboard','airpodspro','jblheadphones','galaxywatch','ankercharger','sandiskssd'];
(async () => {
  const batch = db.batch();
  OLD.forEach((id) => batch.delete(db.collection('products').doc(id)));
  await batch.commit();
  console.log(`Deleted ${OLD.length} old products.`);
})().catch((e) => { console.error(e); process.exit(1); });
