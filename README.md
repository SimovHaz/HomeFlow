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
| Sign-in | Google only (`google_sign_in` → Firebase Auth). Free, works for sideloaded builds |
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
invites/{code}                      householdId, householdName, createdByUid, expiresAt
households/{hid}                    name, currency, memberUids[], joinCode
  members/{uid}                     Firebase Auth user with access (+ last profile used)
  profiles/{pid}                    parent: name, avatar, color, ownerUid, pinLength
  profileSecrets/{pid}              salted PBKDF2 PIN hash, verified on device
  accounts/{aid}                    name, kind, ownerProfileId|null (shared), balanceMinor,
                                    openingBalanceMinor (not a ledger entry)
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
- **Money model.** Every entry is Spend (`expense`), Receive (`income`) or
  Move (`transfer`), plus Fix balance (`adjustment`) on the account screen.
  Categories have a kind (spend or receive). A refund is income in the
  `refund` category with `refundForCategoryId`: reports subtract it from that
  category's spending instead of counting it as income. "Money taken" is a
  move into an account a parent owns from one they don't, usually their cash
  wallet ("Take cash" creates it). Moves are never counted as spending or
  income (`MonthlySummary`). Entries from the old model (`withdrawal`,
  `deposit`) are read as the new types and rewritten once on app start.
- **Scheduled entries.** Any kind can be scheduled (rent, salary, monthly
  savings move). A fixed amount is recorded automatically; a varying one waits
  in the timeline and the parent confirms it with the real amount. Recorded
  occurrences can be edited: rules require `editedAt` to be the server time,
  which a duplicate generator write never has.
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

## What's in the app

- **Timeline** (home): shared entries grouped by day, filters by parent,
  account, type and month, "coming up" scheduled payments, and manual payments
  waiting for a tap to confirm.
- **Quick add** (centre +): expense / money taken / money added / transfer,
  preset amounts plus the amounts you use most, keypad, and per-phone memory
  of the last account, payment method and category. Undo from the snackbar.
- **Accounts**: shared and per-parent accounts with balances, history, quick
  actions, balance adjustment, archive.
- **Scheduled payments** (from the timeline and accounts): frequency, start/end,
  auto-record or confirm, amount changes with an effective date (history kept),
  pause / resume / stop.
- **Needs**: shared checklist ("2 milk" sets the quantity); ticking an item
  offers to record the expense.
- **Reports**: month picker, totals vs last month, 6-month trend, by category
  (tap to see entries), by parent, cash vs card, scheduled vs occasional, by
  account, balance changes, still to pay this month.

## First-time setup

1. Install the CLIs:
   ```sh
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   ```
2. In the Firebase console:
   - **Authentication → Sign-in method → Google**: enable it.
   - **Firestore Database**: create it (production mode).
3. Android only: register your debug signing SHA-1 so Google sign-in works.
   ```sh
   keytool -list -v -alias androiddebugkey -storepass android \
     -keystore ~/.android/debug.keystore | grep SHA1
   ```
   Add it under **Project settings → Your apps → Android app → SHA
   certificate fingerprints**. Do this before step 4 so
   `google-services.json` includes the OAuth clients.
4. From the repo root, connect the app (after enabling Google, so the config
   files contain the OAuth client IDs):
   ```sh
   flutterfire configure --project=<your-project-id> --platforms=ios,android
   ```
   This overwrites `lib/firebase_options.dart` and writes
   `ios/Runner/GoogleService-Info.plist` and `android/app/google-services.json`.
   These hold client identifiers, not secrets.
5. iOS only: add the reversed client ID as a URL scheme so Google can hand
   control back to the app. Copy `REVERSED_CLIENT_ID` from
   `GoogleService-Info.plist` into `ios/Runner/Info.plist`:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>com.googleusercontent.apps.XXXXXXXX</string>
       </array>
     </dict>
   </array>
   ```
6. Deploy the rules: `firebase deploy --only firestore:rules`
7. `flutter pub get && flutter run`

Without step 4 the app still builds and launches into a "Firebase is not
configured" screen.

### Second parent

In **Settings → Invite the other parent**, the app shows a 6-character code
valid for 48 hours. On the other phone: sign in with Google, choose **Join**,
enter the code. The invite is consumed when used.

## Development

```sh
flutter analyze
flutter test
flutter gen-l10n   # after editing lib/l10n/*.arb (also runs on pub get/build)

# Firestore security rules, against the local emulator (needs Java + Node)
cd rules_test && npm install && npm test
```
