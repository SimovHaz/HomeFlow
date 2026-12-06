import 'dart:convert';

import 'transaction.dart';

/// What this phone remembers to pre-fill the quick-add sheet: last account per
/// type, last payment method and category, and how often each amount is used.
class EntryDefaults {
  const EntryDefaults({
    this.accountByType = const {},
    this.toAccountByType = const {},
    this.method,
    this.categoryId,
    this.incomeCategoryId,
    this.amountCounts = const {},
  });

  static const empty = EntryDefaults();

  /// The preset buttons from the spec.
  static const presets = [500, 1000, 2000, 5000, 10000, 20000];

  final Map<String, String> accountByType;
  final Map<String, String> toAccountByType;
  final PaymentMethod? method;
  final String? categoryId;

  /// Last category used for money received.
  final String? incomeCategoryId;

  /// Category to pre-select for a new entry of [type].
  String? categoryFor(TxType type) => switch (type) {
    TxType.expense => categoryId,
    TxType.income => incomeCategoryId ?? 'salary',
    _ => null,
  };

  /// Amount in minor units → times used (expenses only).
  final Map<int, int> amountCounts;

  /// Up to [n] amounts used at least twice that aren't presets, most used
  /// first.
  List<int> frequentAmounts({int n = 3}) {
    final entries =
        amountCounts.entries
            .where((e) => e.value >= 2 && !presets.contains(e.key))
            .toList()
          ..sort((a, b) {
            final c = b.value.compareTo(a.value);
            return c != 0 ? c : a.key.compareTo(b.key);
          });
    return [for (final e in entries.take(n)) e.key];
  }

  /// Learns from a recorded transaction.
  EntryDefaults remember(Txn t) {
    final counts = Map<int, int>.of(amountCounts);
    if (t.type == TxType.expense) {
      counts.update(t.amountMinor, (v) => v + 1, ifAbsent: () => 1);
      // Keep the map small.
      if (counts.length > 40) {
        final smallest = counts.entries.reduce(
          (a, b) => a.value <= b.value ? a : b,
        );
        counts.remove(smallest.key);
      }
    }
    return EntryDefaults(
      accountByType: {...accountByType, t.type.name: t.accountId},
      toAccountByType: {
        ...toAccountByType,
        if (t.toAccountId != null) t.type.name: t.toAccountId!,
      },
      method: t.type == TxType.expense ? (t.paymentMethod ?? method) : method,
      categoryId: t.type == TxType.expense
          ? (t.categoryId ?? categoryId)
          : categoryId,
      incomeCategoryId: t.type == TxType.income && !t.isRefund
          ? (t.categoryId ?? incomeCategoryId)
          : incomeCategoryId,
      amountCounts: counts,
    );
  }

  String encode() => jsonEncode({
    'accountByType': accountByType,
    'toAccountByType': toAccountByType,
    'method': method?.name,
    'categoryId': categoryId,
    'incomeCategoryId': incomeCategoryId,
    'amountCounts': {for (final e in amountCounts.entries) '${e.key}': e.value},
  });

  factory EntryDefaults.decode(String? raw) {
    if (raw == null) return empty;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final m = j['method'] as String?;
      return EntryDefaults(
        accountByType: Map<String, String>.from(
          j['accountByType'] as Map? ?? const {},
        ),
        toAccountByType: Map<String, String>.from(
          j['toAccountByType'] as Map? ?? const {},
        ),
        method: m == null
            ? null
            : PaymentMethod.values.where((e) => e.name == m).firstOrNull,
        categoryId: j['categoryId'] as String?,
        incomeCategoryId: j['incomeCategoryId'] as String?,
        amountCounts: {
          for (final e in (j['amountCounts'] as Map? ?? const {}).entries)
            int.parse(e.key as String): (e.value as num).toInt(),
        },
      );
    } catch (_) {
      return empty;
    }
  }
}
