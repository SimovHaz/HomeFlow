# HomeFlow

Home spending tracker for a household: each parent logs what they pay, and the
app shows who spent what. Flutter (iOS + Android) on Firebase (Auth + Firestore).

## Stack

| Concern | Choice |
| --- | --- |
| State management | [Riverpod 3](https://riverpod.dev) (`flutter_riverpod`, no codegen) |
| Routing | [go_router](https://pub.dev/packages/go_router), auth redirect in `lib/app/router.dart` |
| Backend | `firebase_core`, `firebase_auth`, `cloud_firestore` |
| Money | Integer minor units (cents) + ISO currency per household |

## Layout

```
lib/
  main.dart                  Firebase init, falls back to a setup screen if unconfigured
  firebase_options.dart      PLACEHOLDER, overwritten by `flutterfire configure`
  app/                       App widget, router, theme
  core/                      Firebase providers, money helpers
  features/
    auth/                    AuthRepository + sign-in screen
    household/               Household/Member model, repository, home screen
    expenses/                Expense model, repository, list + add screens
```

Each feature is split into `domain/` (plain models), `data/` (Firestore
repositories + Riverpod providers) and `presentation/` (widgets).

## Firestore model

```
households/{householdId}
  name, currency, memberIds: [uid], members: { uid: { displayName } }, createdAt
households/{householdId}/expenses/{expenseId}
  payerId, amountMinor, category, date, note, createdBy, createdAt
```

Security rules are in `firestore.rules` (members only).

## First-time setup

Requires the Flutter SDK (stable) and Xcode / Android Studio.

1. Install the CLIs:
   ```sh
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   ```
2. From the repo root, connect your existing Firebase project:
   ```sh
   flutterfire configure --project=<your-project-id> --platforms=ios,android
   ```
   This overwrites `lib/firebase_options.dart` and writes
   `ios/Runner/GoogleService-Info.plist` and `android/app/google-services.json`.
   These hold client identifiers, not secrets; committing them is common, but
   add them to `.gitignore` if you prefer to keep them out of the repo.
3. In the Firebase console, enable **Authentication → Anonymous** and create a
   **Firestore** database.
4. Deploy the rules: `firebase deploy --only firestore:rules`
5. Run: `flutter pub get && flutter run`

Without step 2 the app still builds and launches, showing a "Firebase is not
configured" screen.

## Development

```sh
flutter analyze
flutter test
```
