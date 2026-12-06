import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../household/data/household_repository.dart';
import '../domain/expense.dart';

class ExpenseRepository {
  ExpenseRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, Object?>> _expenses(String householdId) =>
      _db.collection('households').doc(householdId).collection('expenses');

  /// Expenses with `date` in [from, to), newest first.
  Stream<List<Expense>> watchBetween(
    String householdId, {
    required DateTime from,
    required DateTime to,
  }) =>
      _expenses(householdId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
          .where('date', isLessThan: Timestamp.fromDate(to))
          .orderBy('date', descending: true)
          .snapshots()
          .map((s) => s.docs.map(Expense.fromDoc).toList());

  Future<void> add(String householdId, Expense expense) =>
      _expenses(householdId).add({
        ...expense.toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> delete(String householdId, String expenseId) =>
      _expenses(householdId).doc(expenseId).delete();
}

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => ExpenseRepository(ref.watch(firestoreProvider)),
);

/// Current calendar month's expenses for the user's household.
final currentMonthExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final household = ref.watch(currentHouseholdProvider).value;
  if (household == null) return Stream.value(const []);
  final now = DateTime.now();
  return ref.watch(expenseRepositoryProvider).watchBetween(
        household.id,
        from: DateTime(now.year, now.month),
        to: DateTime(now.year, now.month + 1),
      );
});
