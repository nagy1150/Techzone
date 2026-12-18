# TECHZONE — Electronics & Gaming Store (Flutter + Firebase)

TECHZONE is an educational Flutter electronics and gaming e-commerce application. It sells smartphones, laptops, gaming gear, audio equipment, wearables, and accessories.

## Features

- **Authentication:** Email/password sign-up, login, logout, form validation via Firebase Authentication.
- **Storefront:** Real-time product listings loaded from Cloud Firestore, category chips, brand filter, text search, sort by price.
- **Product details:** Image URL, title, category, brand, price, description, stock; wishlist toggle and add-to-cart.
- **Product comparison:** Compare two selected Firestore products side-by-side (name, price, category, brand, stock, description).
- **Wishlist:** Add/remove favorites, stored per user in Firestore.
- **Cart:** Add/remove items, adjust quantities, calculate total in EGP; cart is stored in Firestore.
- **Orders:** Demo cash-on-delivery checkout, saves order history and clears cart.
- **Profile:** Read/edit display name and logout.

## First-time setup — REQUIRED

1. Extract ZIP, open project folder in VS Code.
2. Run `flutter pub get`.
3. The ZIP includes source files and a minimal web folder; generate the platform files on your computer using `flutter create . --platforms=android,web` from inside the extracted project directory (on Windows you can add `,windows`). iOS requires macOS.
4. Create your own Firebase project at https://console.firebase.google.com/.
5. Enable **Authentication > Sign-in method > Email/Password**.
6. Create a **Cloud Firestore** database.
7. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`, then run `flutterfire configure` and select the Firebase project and platforms. This replaces the included placeholder `lib/firebase_options.dart` with settings matching YOUR Firebase account.
8. In Firebase Console > Firestore Database > Rules, paste `firestore.rules` and **Publish**.
9. In Firestore > Data, create a top-level collection `products`. Use each object in `sample_products.json` as a separate document; use its `id` as the document ID. Fields: `name` (string), `brand` (string), `category` (string), `description` (string), `price` (number), `stock` (number), `imageUrl` (string). You must import/create the documents yourself; they are NOT seeded automatically. `imageUrl` can be a provided bundled illustration path like `assets/products/iphone15.png` (included in this ZIP), a publicly accessible photo URL you have permission to use, or empty for an icon. The included product illustrations are decorative, not photos of actual merchandise.
10. Run `flutter run -d chrome` or choose an Android device if Android scaffold is generated.

## Cloud Firestore data paths

```
products/{productId}
  name, brand, category, description, price, stock, imageUrl
users/{uid}
  name, email, createdAt
users/{uid}/cart/{productId}
  productId, quantity
users/{uid}/favorites/{productId}
  productId, addedAt
users/{uid}/orders/{orderId}
  items, total, status, paymentMethod, createdAt
```

## Demo for final evaluation

1. Sign up then log in with Firebase Authentication.
2. Display products from Firestore; filter by category `Gaming`, then search for `mouse`.
3. Use **Compare** on the shop page to compare two products.
4. Open details; add to favorites and cart.
5. Change cart quantity; demonstrate automatic total calculation.
6. Place the demo order and view it in Order History.
7. Edit your profile name, log out and log in again.

## Important notes

- **This code has not been compiled or run in this environment.** Do not claim final functionality until you configure Firebase and verify the app on a device.
- This is an educational/demo checkout. It does **not** process payments, decrement inventory or enforce authoritative inventory/order pricing on a server. A production store would use backend order validation, inventory control and a payment provider.
- The product list is stored in Firestore (no hardcoded store catalog in Flutter). The JSON file is an optional manually entered sample dataset with **illustrative prices**, not verified live retail prices.
- `firebase_options.dart` must be generated using FlutterFire CLI for your own Firebase project.

See `REQUIREMENTS_CHECKLIST.md` for a feature-by-feature verification plan and lecture concept mapping.
