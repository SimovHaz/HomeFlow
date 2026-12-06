// PLACEHOLDER — replace by running `flutterfire configure` from the repo root.
//
// `flutterfire configure --project=<your-firebase-project-id> --platforms=ios,android`
// overwrites this file with the real options for your Firebase project and
// also writes ios/Runner/GoogleService-Info.plist and
// android/app/google-services.json.
//
// Until then, `DefaultFirebaseOptions.currentPlatform` throws, and the app
// boots into a "Firebase not configured" screen instead of crashing.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase is not configured yet. Run `flutterfire configure` '
      'to generate lib/firebase_options.dart.',
    );
  }
}
