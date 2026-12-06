import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/app/firebase_setup_screen.dart';

void main() {
  testWidgets('shows setup instructions when Firebase is missing', (
    tester,
  ) async {
    await tester.pumpWidget(FirebaseSetupScreen(error: 'boom'));
    expect(find.text('Firebase is not configured'), findsOneWidget);
    expect(find.text('boom'), findsOneWidget);
  });
}
