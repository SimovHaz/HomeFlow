import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/app/placeholder_screen.dart';
import 'package:homeflow/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Locale locale) => tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const PlaceholderScreen(title: 'x', icon: Icons.add),
    ),
  );

  testWidgets('Arabic is right-to-left', (tester) async {
    await pump(tester, const Locale('ar'));
    final ctx = tester.element(find.byType(PlaceholderScreen));
    expect(Directionality.of(ctx), TextDirection.rtl);
    expect(find.text('قريبًا'), findsOneWidget);
  });

  testWidgets('French is left-to-right', (tester) async {
    await pump(tester, const Locale('fr'));
    final ctx = tester.element(find.byType(PlaceholderScreen));
    expect(Directionality.of(ctx), TextDirection.ltr);
    expect(find.text('Bientôt disponible'), findsOneWidget);
  });
}
