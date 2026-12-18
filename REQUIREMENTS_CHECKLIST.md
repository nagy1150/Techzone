# TECHZONE — Final Project Requirements Checklist

This checklist maps the instructor's assignment to implemented Flutter features.

| Requirement | Code location / Firebase path | How to verify |
|---|---|---|
| Sign up, log in, log out | `AuthPage`, `ProfilePage`, Firebase Auth | Create account; log out; log in again |
| Input validation | `AuthPage`, `Form` and `TextFormField` | Try a bad email / short password |
| Home products | `ShopPage` Firestore `products` stream | Add products in Firestore; see them in home |
| Categories | `ShopPage` ChoiceChips | Pick Gaming / Smartphones |
| Product details | `ProductDetails` | Tap a card; check photo/name/price/description |
| Search and filter | `ShopPage` query/category/brand + sort | Search for mouse; filter Gaming |
| Favorites | `ProductDetails`, `FavoritesPage`; `users/{uid}/favorites` | Heart a product; check Wishlist |
| Shopping cart | `addToCart`, `CartPage`; `users/{uid}/cart` | Add an item, +/- quantity, remove item |
| Total price | `CartPage` total | Increase quantity; total updates |
| User profile | `ProfilePage`; `users/{uid}` | Change display name; log in again |
| Place orders | `CartPage._checkout`; `users/{uid}/orders` | Confirm COD demo order |
| Order history | `OrdersPage` | Open Orders tab after checkout |
| Firebase Authentication | `firebase_auth` | Confirm new user in Firebase Console |
| Cloud Firestore users/products/cart/orders | `cloud_firestore` | Confirm documents in Firebase Console |
| Firebase Storage | Optional, not required for URL images | Bundled local product illustrations are included; Storage is optional |

## Important

- Firebase is **not included in the ZIP**: replace the placeholder generated `lib/firebase_options.dart` by running `flutterfire configure` for your Firebase project.
- Products are loaded from Firestore, not from a hardcoded Dart list. The supplied `sample_products.json` is example input data; you must create the `products` documents.
- Order checkout is a **demo** with cash on delivery, not real payment processing or a production inventory system.
- The source has **not been compiled/tested in this environment**. Verify it after Firebase setup before presenting.

## Course concepts you can explain

- **StatelessWidget:** `ProductCard`, `ProductDetails`, `OrdersPage`.
- **StatefulWidget + setState:** `AuthPage` show/hide password, `ShopPage` filters, `StoreShell` tab selection.
- **TextEditingController + Form + validation:** `AuthPage`.
- **Navigation:** `Navigator.push` to `ProductDetails`, `Navigator.pop` from dialogs/back button.
- **Layouts:** `Row`, `Column`, `ListView.builder`, `SliverGrid`, `Card`, `Stack` concepts.
- **Firestore streams:** `StreamBuilder` reflects live product/cart/order changes.
