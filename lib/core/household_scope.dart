import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/household/data/household_repository.dart';

/// The current household's id, or null while loading / signed out.
final householdIdProvider = Provider<String?>(
  (ref) => ref.watch(currentHouseholdProvider).value?.id,
);

/// ISO currency code used to display money.
final currencyProvider = Provider<String>(
  (ref) => ref.watch(currentHouseholdProvider).value?.currency ?? 'EUR',
);
