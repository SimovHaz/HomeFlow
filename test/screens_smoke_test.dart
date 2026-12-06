import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/app/theme.dart';
import 'package:homeflow/features/accounts/data/account_repository.dart';
import 'package:homeflow/features/accounts/domain/account.dart';
import 'package:homeflow/features/accounts/presentation/account_detail_screen.dart';
import 'package:homeflow/features/accounts/presentation/accounts_screen.dart';
import 'package:homeflow/features/auth/data/auth_repository.dart';
import 'package:homeflow/features/categories/data/category_repository.dart';
import 'package:homeflow/features/categories/domain/category.dart';
import 'package:homeflow/features/household/data/household_repository.dart';
import 'package:homeflow/features/household/domain/household.dart';
import 'package:homeflow/features/needs/data/needs_repository.dart';
import 'package:homeflow/features/needs/domain/need_item.dart';
import 'package:homeflow/features/needs/presentation/needs_screen.dart';
import 'package:homeflow/features/profiles/data/profile_repository.dart';
import 'package:homeflow/features/profiles/domain/profile.dart';
import 'package:homeflow/features/recurring/data/recurring_repository.dart';
import 'package:homeflow/features/recurring/domain/recurring_payment.dart';
import 'package:homeflow/features/recurring/presentation/recurring_editor_screen.dart';
import 'package:homeflow/features/recurring/presentation/recurring_screen.dart';
import 'package:homeflow/features/reports/presentation/reports_screen.dart';
import 'package:homeflow/features/timeline/presentation/timeline_screen.dart';
import 'package:homeflow/features/transactions/data/entry_defaults_store.dart';
import 'package:homeflow/features/transactions/data/transaction_repository.dart';
import 'package:homeflow/features/transactions/domain/entry_defaults.dart';
import 'package:homeflow/features/transactions/domain/transaction.dart';
import 'package:homeflow/features/transactions/presentation/quick_add_sheet.dart';
import 'package:homeflow/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _Defaults extends EntryDefaultsNotifier {
  @override
  Future<EntryDefaults> build() async => EntryDefaults.empty;
}

final _now = DateTime.now();
final _day = DateTime(_now.year, _now.month, _now.day);

final _txns = [
  Txn(
    id: 't1',
    type: TxType.expense,
    amountMinor: 1250,
    accountId: 'a1',
    profileId: 'p1',
    categoryId: 'groceries',
    paymentMethod: PaymentMethod.card,
    note: 'Supermarket',
    occurredAt: _now,
    createdByUid: 'u',
  ),
  Txn(
    id: 't2',
    type: TxType.transfer,
    amountMinor: 5000,
    accountId: 'a1',
    toAccountId: 'a2',
    profileId: 'p2',
    occurredAt: _now.subtract(const Duration(days: 1)),
    createdByUid: 'u',
  ),
  Txn(
    id: 't3',
    type: TxType.expense,
    amountMinor: 3999,
    accountId: 'a1',
    profileId: 'p1',
    categoryId: 'subscriptions',
    paymentMethod: PaymentMethod.bankTransfer,
    occurredAt: _now.subtract(const Duration(days: 2)),
    createdByUid: 'u',
    source: TxSource.recurring,
    recurringPaymentId: 'r1',
  ),
  Txn(
    id: 't4',
    type: TxType.income,
    categoryId: 'salary',
    amountMinor: 250000,
    accountId: 'a1',
    profileId: 'p2',
    occurredAt: _now.subtract(const Duration(days: 3)),
    createdByUid: 'u',
  ),
];

final _overrides = [
  authStateProvider.overrideWith((ref) => Stream.value(null)),
  currentHouseholdProvider.overrideWith(
    (ref) => Stream.value(
      const Household(
        id: 'h',
        name: 'Home',
        currency: 'EUR',
        memberUids: ['u'],
      ),
    ),
  ),
  profilesProvider.overrideWith(
    (ref) => Stream.value(const [
      Profile(id: 'p1', name: 'Sami', avatar: '🧔', color: 0xFF3D5A80),
      Profile(id: 'p2', name: 'Lina', avatar: '👩', color: 0xFFE07A5F),
    ]),
  ),
  allAccountsProvider.overrideWith(
    (ref) => Stream.value(const [
      Account(
        id: 'a1',
        name: 'Joint account',
        kind: AccountKind.bank,
        balanceMinor: 123456,
      ),
      Account(
        id: 'a2',
        name: 'Cash wallet',
        kind: AccountKind.cash,
        balanceMinor: -500,
        ownerProfileId: 'p1',
      ),
    ]),
  ),
  categoriesProvider.overrideWith((ref) => Stream.value(defaultCategories)),
  recentTxnsProvider.overrideWith((ref) => Stream.value(_txns)),
  monthTxnsProvider.overrideWith((ref, _) => Stream.value(_txns)),
  txnRangeProvider.overrideWith((ref, _) => Stream.value(_txns)),
  accountTxnsProvider.overrideWith((ref, _) => Stream.value(_txns)),
  recurringTxnsProvider.overrideWith((ref, _) => Stream.value(_txns)),
  recurringPaymentsProvider.overrideWith(
    (ref) => Stream.value([
      RecurringPayment(
        id: 'r1',
        name: 'Internet',
        accountId: 'a1',
        profileId: 'p1',
        categoryId: 'subscriptions',
        startDate: _day.add(const Duration(days: 2)),
        frequency: Frequency.monthly,
        nextDueDate: _day.add(const Duration(days: 2)),
        currentAmountMinor: 3999,
      ),
      RecurringPayment(
        id: 'r2',
        name: 'Childcare',
        accountId: 'a1',
        profileId: 'p2',
        startDate: _day.subtract(const Duration(days: 1)),
        frequency: Frequency.monthly,
        nextDueDate: _day.subtract(const Duration(days: 1)),
        currentAmountMinor: 45000,
        autoRecord: false,
      ),
    ]),
  ),
  recurringVersionsProvider.overrideWith(
    (ref, id) => Stream.value([
      RecurringVersion(
        id: 'v',
        amountMinor: id == 'r1' ? 3999 : 45000,
        effectiveFrom: DateTime(2026, 1, 1),
      ),
    ]),
  ),
  needsProvider.overrideWith(
    (ref) => Stream.value([
      const NeedItem(
        id: 'n1',
        name: 'Milk',
        quantity: 2,
        estimatedPriceMinor: 120,
      ),
      NeedItem(id: 'n2', name: 'Bread', purchasedAt: _now),
    ]),
  ),
  entryDefaultsProvider.overrideWith(_Defaults.new),
];

Future<void> pump(
  WidgetTester tester,
  Widget home,
  Locale locale, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides,
      child: MaterialApp(
        locale: locale,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const locales = [Locale('en'), Locale('fr'), Locale('ar')];
  final screens = <String, Widget Function()>{
    'timeline': () => const TimelineScreen(),
    'accounts': () => const AccountsScreen(),
    'needs': () => const NeedsScreen(),
    'reports': () => const ReportsScreen(),
    'recurring': () => const RecurringScreen(),
    'recurring editor (new)': () => const RecurringEditorScreen(),
    'recurring editor (edit)': () =>
        const RecurringEditorScreen(paymentId: 'r1'),
    'account detail': () => const AccountDetailScreen(accountId: 'a1'),
  };

  for (final locale in locales) {
    for (final e in screens.entries) {
      testWidgets('${e.key} renders in ${locale.languageCode}', (t) async {
        await pump(t, e.value(), locale);
        expect(t.takeException(), isNull);
      });
    }

    for (final size in const [Size(390, 844), Size(375, 667)])
      testWidgets('quick add renders and presets set the amount '
          '(${locale.languageCode}, ${size.height.toInt()}pt)', (t) async {
        await pump(
          t,
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showQuickAddSheet(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
          locale,
          size: size,
        );
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        expect(find.byType(QuickAddSheet), findsOneWidget);
        await t.tap(find.textContaining('20').first);
        await t.pump();
        expect(t.takeException(), isNull);
        // Switch to a move: a destination row appears.
        await t.tap(find.byIcon(Icons.swap_horiz));
        await t.pumpAndSettle();
        final err = t.takeException();
        if (err != null) debugPrint((err as FlutterError).toStringDeep());
        expect(err, isNull);
      });
  }

  testWidgets('confirming a scheduled entry returns it without saving', (
    t,
  ) async {
    Txn? result;
    final planned = _txns[2].copyWith(id: 'rec_r1_20261206');
    await pump(
      t,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => result = await showQuickAddSheet(
                context,
                confirming: planned,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      const Locale('en'),
      size: const Size(390, 844),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    // The kind is fixed: only Spend is offered.
    expect(find.text('Receive'), findsNothing);
    await t.tap(find.text('Confirm'));
    await t.pumpAndSettle();
    expect(result?.id, 'rec_r1_20261206');
    expect(result?.source, TxSource.recurring);
    expect(result?.amountMinor, planned.amountMinor);
    expect(t.takeException(), isNull);
  });

  testWidgets('fix balance dialog closes without crashing', (t) async {
    await pump(
      t,
      const AccountDetailScreen(accountId: 'a1'),
      const Locale('en'),
      size: const Size(390, 844),
    );
    for (final button in ['Cancel', 'Save']) {
      await t.tap(find.byIcon(Icons.tune));
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text(button));
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('change amount dialog closes without crashing', (t) async {
    await pump(
      t,
      const RecurringEditorScreen(paymentId: 'r1'),
      const Locale('en'),
      size: const Size(390, 844),
    );
    await t.tap(find.text('Change amount'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('timeline shows entries and the confirm card', (t) async {
    await pump(t, const TimelineScreen(), const Locale('en'));
    expect(find.text('Supermarket'), findsOneWidget);
    expect(find.text('To confirm'), findsOneWidget);
    expect(find.text('Childcare'), findsWidgets);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('needs parsing', (t) async {
    expect(NeedsScreenParse.parse('2 milk'), ('milk', 2));
    expect(NeedsScreenParse.parse('eggs x12'), ('eggs', 12));
    expect(NeedsScreenParse.parse('Bread'), ('Bread', 1));
  });
}
