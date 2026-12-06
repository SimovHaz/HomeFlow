import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/accounts/domain/account.dart';
import 'package:homeflow/features/categories/domain/category.dart';
import 'package:homeflow/features/needs/domain/need_item.dart';
import 'package:homeflow/features/profiles/domain/profile.dart';
import 'package:homeflow/features/recurring/domain/recurring_payment.dart';

void main() {
  test('models round-trip through JSON', () {
    const account = Account(
      id: 'a',
      name: 'Joint',
      kind: AccountKind.bank,
      balanceMinor: 120050,
    );
    expect(Account.fromJson('a', account.toJson()).toJson(), account.toJson());
    expect(account.isShared, isTrue);

    const profile = Profile(
      id: 'p',
      name: 'Sami',
      avatar: '🧔',
      color: 0xFF0000FF,
      pinLength: 4,
    );
    expect(Profile.fromJson('p', profile.toJson()).toJson(), profile.toJson());
    expect(profile.toJson().containsKey('pin'), isFalse);

    final need = NeedItem(
      id: 'n',
      name: 'Milk',
      quantity: 2,
      purchasedAt: DateTime(2026),
    );
    expect(NeedItem.fromJson('n', need.toJson()).purchased, isTrue);

    final rp = RecurringPayment(
      id: 'r',
      name: 'Rent',
      accountId: 'a',
      profileId: 'p',
      startDate: DateTime(2026, 1, 1),
      frequency: const Frequency(FrequencyUnit.month, 1),
      nextDueDate: DateTime(2026, 2, 1),
      currentAmountMinor: 90000,
      autoRecord: false,
    );
    expect(RecurringPayment.fromJson('r', rp.toJson()).toJson(), rp.toJson());
  });

  test('default categories have unique ids', () {
    final ids = defaultCategories.map((c) => c.id).toSet();
    expect(ids.length, defaultCategories.length);
  });

  test('older households get new seeded categories, next to Transport', () {
    final stored = [
      for (final c in defaultCategories)
        if (c.id != 'fuel' && c.id != 'vehicle' && c.id != 'salary') c,
    ];
    final ids = withDefaultCategories(stored).map((c) => c.id).toList();
    expect(ids, containsAll(['fuel', 'vehicle', 'salary']));
    expect(ids.indexOf('fuel'), ids.indexOf('transport') - 1);
    expect(ids.indexOf('vehicle'), ids.indexOf('transport') + 1);
  });
}
