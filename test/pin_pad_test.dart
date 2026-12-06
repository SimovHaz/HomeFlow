import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/profiles/presentation/pin_pad.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('completes after the right number of digits', (tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PinPad(length: 4, onCompleted: (pin) => result = pin),
        ),
      ),
    );
    for (final d in ['1', '9', '9']) {
      await tester.tap(find.text(d).first);
    }
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.tap(find.text('8'));
    expect(result, isNull);
    await tester.tap(find.text('0'));
    expect(result, '1980');
  });
}
