import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entry_defaults.dart';
import '../domain/transaction.dart';

/// Per-device smart defaults for quick add, kept in shared preferences.
class EntryDefaultsNotifier extends AsyncNotifier<EntryDefaults> {
  static const _key = 'entry_defaults_v1';
  late final _prefs = SharedPreferencesAsync();

  @override
  Future<EntryDefaults> build() async =>
      EntryDefaults.decode(await _prefs.getString(_key));

  Future<void> remember(Txn t) async {
    final next = (state.value ?? EntryDefaults.empty).remember(t);
    state = AsyncData(next);
    await _prefs.setString(_key, next.encode());
  }
}

final entryDefaultsProvider =
    AsyncNotifierProvider<EntryDefaultsNotifier, EntryDefaults>(
      EntryDefaultsNotifier.new,
    );
