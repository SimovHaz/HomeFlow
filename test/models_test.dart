import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/expenses/domain/expense.dart';
import 'package:homeflow/features/household/domain/household.dart';

void main() {
  test('Household round-trips through JSON and denormalises memberIds', () {
    const h = Household(
      id: 'h1',
      name: 'Home',
      currency: 'EUR',
      members: [
        Member(uid: 'a', displayName: 'Alex'),
        Member(uid: 'b', displayName: 'Sam'),
      ],
    );
    final json = h.toJson();
    expect(json['memberIds'], ['a', 'b']);

    final back = Household.fromJson('h1', json);
    expect(back.members.map((m) => m.displayName), ['Alex', 'Sam']);
    expect(back.memberById('b')?.displayName, 'Sam');
  });

  test('Expense round-trips through JSON', () {
    final e = Expense(
      id: 'e1',
      payerId: 'a',
      amountMinor: 4250,
      category: ExpenseCategory.kids,
      date: DateTime(2026, 12, 1),
      createdBy: 'b',
      note: 'Shoes',
    );
    final json = e.toJson();
    expect(json['date'], isA<Timestamp>());

    final back = Expense.fromJson('e1', json);
    expect(back.amountMinor, 4250);
    expect(back.category, ExpenseCategory.kids);
    expect(back.date, DateTime(2026, 12, 1));
    expect(back.note, 'Shoes');
  });

  test('unknown category falls back to other', () {
    expect(ExpenseCategory.fromName('nope'), ExpenseCategory.other);
  });

  test('totalsByPayer sums per payer', () {
    Expense ex(String payer, int amount) => Expense(
          id: '',
          payerId: payer,
          amountMinor: amount,
          category: ExpenseCategory.other,
          date: DateTime(2026),
          createdBy: payer,
        );
    expect(
      totalsByPayer([ex('a', 100), ex('b', 50), ex('a', 25)]),
      {'a': 125, 'b': 50},
    );
  });
}
