// Makes checkout reduce product stock.
// Run from the project root (next to pubspec.yaml):  node enable_stock_deduction.js
const fs = require('fs');

function patch(file, check, regex, replacement, label) {
  if (!fs.existsSync(file)) { console.error(`! ${file} not found - run this from the project root.`); process.exit(1); }
  let text = fs.readFileSync(file, 'utf8');
  if (text.includes(check)) { console.log(`- ${label}: already patched, skipped.`); return; }
  if (!regex.test(text)) { console.error(`! ${label}: expected code not found. Send me this part of ${file}.`); process.exit(1); }
  fs.copyFileSync(file, file + '.bak');
  const eol = text.includes('\r\n') ? '\r\n' : '\n';
  fs.writeFileSync(file, text.replace(regex, replacement.replace(/\n/g, eol)));
  console.log(`+ ${label}: patched (backup saved as ${file}.bak).`);
}

patch(
  'lib/main.dart',
  'tx.update(productRefs[i]',
  /for \(var i = 0; i < items\.length; i\+\+\) \{\s*tx\.delete\(cartRefs\[i\]\);\s*\}/,
`for (var i = 0; i < items.length; i++) {
          final qty = asNum(cartDocs[i].data()?['quantity']).toInt();
          final currentStock = asNum(productDocs[i].data()?['stock']).toInt();
          tx.update(productRefs[i], {'stock': currentStock - qty});
          tx.delete(cartRefs[i]);
        }`,
  'checkout code (lib/main.dart)'
);

patch(
  'firestore.rules',
  "hasOnly(['stock'])",
  /allow write: if false;/,
`allow create, delete: if false;
      // Signed-in users may only LOWER the stock field (used by checkout).
      allow update: if signedIn() &&
        request.resource.data.diff(resource.data).affectedKeys().hasOnly(['stock']) &&
        request.resource.data.stock is number &&
        request.resource.data.stock >= 0 &&
        request.resource.data.stock < resource.data.stock;`,
  'security rules (firestore.rules)'
);
console.log('\nDone. Now run:  firebase deploy --only firestore:rules   then restart the app.');
