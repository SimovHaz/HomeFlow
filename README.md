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
| Backend | Firebase **Spark (free) plan**: Auth, Cloud Firestore (offline persistence on by default), Crashlytics later |
| No server code | No Cloud Functions or Scheduler (they need Blaze). Recurring payments and PIN checks run in the app; security rules are the server-side guard |
| Reminders | Local notifications scheduled on each phone (phase 7), not FCM |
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
  profiles/{pid}                    parent: name, avatar, color, ownerUid, pinLength
  profileSecrets/{pid}              salted PBKDF2 PIN hash, verified on device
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

- **Members vs profiles.** A member is a Firebase Auth identity; each parent
  signs in on their own phone, and their profile has `ownerUid` set. The PIN
  only locks switching profiles; it is not authentication. Because there's no
  server, the hash is readable by household members and a 4–6 digit PIN could
  be brute-forced from it. That's acceptable for a lock between spouses, not
  for anything stronger. Retry back-off (`PinLockout`) is enforced on device.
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
  deterministic id (`occurrenceTxnId`).
- **Generating recurring payments without a server.** When the app opens or
  resumes, `planDueOccurrences` works out what's due (catching up any missed
  periods) and the app writes it in a Firestore transaction that re-checks
  `nextDueDate`, so two phones can't both record it. As a second guard, the
  rules require the deterministic id and forbid updating a recurring
  transaction, so a duplicate write is rejected along with its balance
  increment. Tradeoff: a payment is recorded the next time either parent opens
  the app, not exactly at midnight on the due date.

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
3. In the Firebase console, create a **Firestore** database and enable
   **Authentication → Anonymous** (temporary, until phase 2 adds Google
   sign-in).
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
