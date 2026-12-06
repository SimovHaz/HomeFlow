import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/firebase_setup_screen.dart';
import 'features/auth/data/auth_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final FirebaseOptions options;
  try {
    options = DefaultFirebaseOptions.currentPlatform;
    await Firebase.initializeApp(options: options);
  } catch (error) {
    // Most likely `flutterfire configure` hasn't been run yet.
    runApp(FirebaseSetupScreen(error: error));
    return;
  }

  runApp(
    ProviderScope(
      overrides: [iosClientIdProvider.overrideWithValue(options.iosClientId)],
      child: const HomeFlowApp(),
    ),
  );
}
