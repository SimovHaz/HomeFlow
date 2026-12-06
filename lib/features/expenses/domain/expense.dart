import 'package:cloud_firestore/cloud_firestore.dart';

/// GUESS: a fixed starter list. Could become per-household custom categories.
enum ExpenseCategory {
  groceries('Groceries'),
  housing('Housing'),
  utilities('Utilities'),
  transport('Transport'),
  kids('Kids'),
  health('Health'),
  leisure('Leisure'),
  other('Other');

  const ExpenseCategory(this.label);
  final String label;

  static ExpenseCategory fromName(String? name) => ExpenseCategory.values
      .firstWhere((c) => c.name == name, orElse: () => ExpenseCategory.other);
}

/// Firestore: `households/{householdId}/expenses/{id}`.
class Expense {
  const Expense({
    required this.id,
    required this.payerId,
    required this.amountMinor,
    required this.category,
    required this.date,
    required this.createdBy,
    this.note = '',
  });

  final String id;

  /// uid of the member who paid.
  final String payerId;

  /// Amount in minor units (cents), always positive.
  final int amountMinor;
  final ExpenseCategory category;
  final DateTime date;
  final String note;

  /// uid of the member who entered it (may differ from the payer).
  final String createdBy;

  Map<String, Object?> toJson() => {
        'payerId': payerId,
        'amountMinor': amountMinor,
        'category': category.name,
        'date': Timestamp.fromDate(date),
        'note': note,
        'createdBy': createdBy,
      };

  factory Expense.fromJson(String id, Map<String, Object?> json) => Expense(
        id: id,
        payerId: json['payerId'] as String? ?? '',
        amountMinor: (json['amountMinor'] as num?)?.toInt() ?? 0,
        category: ExpenseCategory.fromName(json['category'] as String?),
        date: (json['date'] as Timestamp?)?.toDate() ?? DateTime(1970),
        note: json['note'] as String? ?? '',
        createdBy: json['createdBy'] as String? ?? '',
      );

  factory Expense.fromDoc(DocumentSnapshot<Map<String, Object?>> doc) =>
      Expense.fromJson(doc.id, doc.data() ?? const {});
}

/// Sums expenses per payer uid.
Map<String, int> totalsByPayer(Iterable<Expense> expenses) {
  final totals = <String, int>{};
  for (final e in expenses) {
    totals.update(e.payerId, (v) => v + e.amountMinor,
        ifAbsent: () => e.amountMinor);
  }
  return totals;
}
