import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/household/domain/invite.dart';

void main() {
  test('generated codes use the unambiguous alphabet', () {
    final rng = Random(1);
    for (var i = 0; i < 200; i++) {
      final code = Invite.generateCode(rng);
      expect(code.length, Invite.codeLength);
      expect(Invite.normalize(code), code);
      expect(code, isNot(matches(RegExp('[01OIL]'))));
    }
  });

  test('normalize accepts friendly input and rejects junk', () {
    expect(Invite.normalize(' abc-234 '), 'ABC234');
    expect(Invite.normalize('abc 23'), isNull);
    expect(Invite.normalize('ABC23O'), isNull); // O is not in the alphabet
  });

  test('expiry', () {
    final invite = Invite(
      code: 'ABC234',
      householdId: 'h',
      householdName: 'Home',
      createdByUid: 'u',
      expiresAt: DateTime(2026, 12, 8),
    );
    expect(invite.isValidAt(DateTime(2026, 12, 7)), isTrue);
    expect(invite.isValidAt(DateTime(2026, 12, 8)), isFalse);
    expect(Invite.fromJson('ABC234', invite.toJson()).householdName, 'Home');
  });
}
