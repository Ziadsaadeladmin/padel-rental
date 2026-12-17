# Padel Rental

A Flutter app for renting padel equipment. Players browse, search and rent.
The facility owner manages stock, takes returns and reads a daily report.

## Where each requirement lives

| Requirement | File |
| --- | --- |
| Sign-up, login, birthdate calendar | `lib/screens/auth/` |
| Remember me, password recovery | `lib/screens/auth/login_screen.dart`, `lib/data/auth_service.dart` |
| Categories, products, text/voice/barcode search | `lib/screens/player/browse_screen.dart` |
| Barcode camera | `lib/screens/scanner_screen.dart` |
| Cart, quantities, total cost | `lib/screens/player/cart_screen.dart`, `lib/data/cart.dart` |
| Add/edit/delete equipment, price, quantity | `lib/screens/owner/inventory_tab.dart`, `equipment_form.dart` |
| Create categories | `lib/screens/owner/categories_tab.dart` |
| Rentals/returns report by date | `lib/screens/owner/report_tab.dart` |
| Firebase reads, writes and transactions | `lib/data/` |
| Who may do what | `firestore.rules` |

## The Firebase project

The app is connected to the Firebase project `padelrent-me` through
`lib/firebase_options.dart`. Those values identify the project and are not
secrets: `firestore.rules` decide who can read or change data.

After changing the rules, upload them:

```
npx firebase-tools login
npx firebase-tools deploy --only firestore:rules
```

To use a different project, create it, enable Email/Password under
Authentication, create a Firestore database, then run `flutterfire configure`.

### Make someone the owner (admin)

Everyone signs up as a player, and the rules stop anyone promoting themselves.
Sign up in the app, then in the Firebase console open Firestore, `users`, that
person's document, and change `role` from `player` to `owner`.

## Try it without touching the real data

Needs Node and Java. In three terminals:

```
npx firebase-tools emulators:start --project demo-padel
node tool/seed_emulator.mjs
flutter run --dart-define=USE_EMULATOR=true
```

On an Android emulator, also pass `--dart-define=EMULATOR_HOST=10.0.2.2`.
The demo logins are listed in `tool/seed_emulator.mjs`.
In a browser, log out before reloading the page: with a saved session, the
Firebase web plugin can miss the emulator setting.

## Look and loading states

- `lib/theme.dart` holds every colour and text style. The app is light only.
- `lib/widgets/brand.dart` has the logo, the splash screen and `withLoading`, the cover shown while a rental is saved.
- `lib/widgets/skeletons.dart` has the loading placeholders. Pass one to `StreamView(loading: ...)` on any new screen.
- Fonts are Archivo and Figtree, bundled in `assets/fonts` with their open licences.

## Data

| Collection | Fields |
| --- | --- |
| `users/{uid}` | name, email, birthdate, role |
| `categories/{id}` | name |
| `equipment/{id}` | name, description, categoryId, barcode, pricePerDay, availableQuantity, imageUrl |
| `rentals/{id}` | userId, customerName, items, quantities, days, total, rentedAt, returnedAt |

Submitting a rental runs in one transaction that checks stock, lowers it and
saves the rental, so two players cannot rent the last racket.

The rules verify stock but not `total`, because they cannot add up a list. The
app computes it from server prices. Before taking online payments, move
submission to a Cloud Function.

## Checks

```
flutter analyze
flutter test
```
