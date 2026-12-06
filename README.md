# HomeFlow

A household money journal for couples: what did we spend, who spent or took
the money, from which account, what's coming up, and what do we need to buy.
Flutter (iOS + Android) on Firebase.

## Stack

| Concern | Choice |
| --- | --- |
| State management | [Riverpod 3](https://riverpod.dev) (`flutter_riverpod`, no codegen) |
| Routing | [go_router](https://pub.dev/packages/go_router), `StatefulShellRoute` for the bottom nav |
| Localisation | `gen-l10n`, English / French / Arabic (RTL), ARB files in `lib/l10n/` |
| Backend | Firebase Auth, Cloud Firestore (offline persistence on by default on mobile) |
| Later phases | Cloud Functions + Scheduler, FCM, App Check, Crashlytics |
| Money | Integer minor units (cents), one ISO currency per household |

## Layout

```
lib/
  main.dart                 Firebase init; falls back to a setup screen if unconfigured
  firebase_options.dart     PLACEHOLDER, overwritten by `flutterfire configure`
  app/                      App widget, router, bottom-nav shell, theme
  core/                     Firebase providers, Firestore paths/JSON helpers, money
  l10n/                     ARB files + generated localizations (gen/)
  features/<feature>/
    domain/                 Plain Dart models + pure logic (unit-tested)
    data/                   Firestore repositories + Riverpod providers
    presentation/           Screens and widgets
```

Features: `auth`, `household`, `profiles`, `accounts`, `categories`,
`transactions`, `recurring`, `needs`, `reports`, `timeline`.

## Data model

Everything is scoped under one household so a single membership check secures it.

```
households/{hid}                    name, currency, memberUids[]
  members/{uid}                     Firebase Auth user with access (+ last profile used)
  profiles/{pid}                    parent: name, avatar, color, pinLength
  profileSecrets/{pid}              PIN hash + attempts. Cloud Functions only
  accounts/{aid}                    name, kind, ownerProfileId|null (shared), balanceMinor
  categories/{cid}                  name, emoji, color (seeded on creation)
  transactions/{tid}                type, amountMinor, accountId, toAccountId,
                                    profileId, categoryId, paymentMethod, occurredAt,
                                    source (manual|recurring|need), recurringPaymentId
  recurringPayments/{rid}           schedule, account, profile, status, autoRecord
    versions/{vid}                  amountMinor + effectiveFrom (append-only)
  needs/{nid}                       name, quantity, est. price, purchasedAt, transactionId
```

Key rules the code relies on:

- **Members vs profiles.** A member is a Firebase Auth identity (a device or a
  person signed in). A profile is a parent shown in the UI. The PIN only
  locks profile switching; it is not authentication.
- **Balances.** `accounts.balanceMinor` only changes via `FieldValue.increment`
  in the same batch that writes the transaction (`Txn.balanceDeltas`), so it's
  atomic and works offline.
- **Transaction types.** Expense, Money taken (`withdrawal`), Money added
  (`deposit`), Transfer, and Adjustment. Reports count only expenses as
  spending; transfers and withdrawals are never double-counted
  (`MonthlySummary`).
- **Recurring payments.** Configuration and amount history (`versions`) are
  separate from the transactions they generate. Each occurrence is written as
  its own transaction with a snapshot of the amount (`amountOn`), under a
  deterministic id (`occurrenceTxnId`) so it can't be recorded twice.

## First-time setup

1. Install the CLIs:
   ```sh
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   ```
2. From the repo root, connect your Firebase project:
   ```sh
   flutterfire configure --project=<your-project-id> --platforms=ios,android
   ```
   This overwrites `lib/firebase_options.dart` and writes
   `ios/Runner/GoogleService-Info.plist` and `android/app/google-services.json`.
   These hold client identifiers, not secrets.
3. In the Firebase console, enable **Authentication → Anonymous** (temporary)
   and create a **Firestore** database.
4. Deploy the rules: `firebase deploy --only firestore:rules`
5. `flutter pub get && flutter run`

Without step 2 the app still builds and launches into a "Firebase is not
configured" screen.

## Development

```sh
flutter analyze
flutter test
flutter gen-l10n   # after editing lib/l10n/*.arb (also runs on pub get/build)
```
