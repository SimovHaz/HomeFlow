import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/paths.dart';
import '../../../core/household_scope.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/category.dart';

final categoriesProvider = StreamProvider<List<Category>>((ref) {
  final hid = ref.watch(householdIdProvider);
  if (hid == null) return Stream.value(const []);
  return ref
      .watch(firestoreProvider)
      .collection(FsPaths.categories(hid))
      .snapshots()
      .map(
        (s) => withDefaultCategories([
          for (final d in s.docs) Category.fromJson(d.id, d.data()),
        ]),
      );
});

/// Categories by id, for quick lookups in lists.
final categoryMapProvider = Provider<Map<String, Category>>((ref) {
  final list = ref.watch(categoriesProvider).value ?? const [];
  return {for (final c in list) c.id: c};
});

/// Seeded categories are shown in the user's language; custom ones as typed.
String categoryLabel(AppLocalizations l10n, Category c) => switch (c.id) {
  'groceries' => l10n.catGroceries,
  'housing' => l10n.catHousing,
  'utilities' => l10n.catUtilities,
  'transport' => l10n.catTransport,
  'fuel' => l10n.catFuel,
  'vehicle' => l10n.catVehicle,
  'kids' => l10n.catKids,
  'health' => l10n.catHealth,
  'eating_out' => l10n.catEatingOut,
  'subscriptions' => l10n.catSubscriptions,
  'leisure' => l10n.catLeisure,
  'other' => l10n.catOther,
  'salary' => l10n.catSalary,
  'allowances' => l10n.catAllowances,
  'refund' => l10n.catRefund,
  'gift' => l10n.catGift,
  'other_income' => l10n.catOtherIncome,
  _ => c.name,
};
