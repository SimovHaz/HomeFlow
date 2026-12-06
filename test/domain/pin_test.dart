import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/profiles/domain/pin.dart';

void main() {
  test('hash verifies the right PIN only and never stores it', () async {
    final secret = await PinHasher.create('4821', iterations: 1000);
    expect(secret.toJson().values, isNot(contains('4821')));
    expect(await PinHasher.verify('4821', secret), isTrue);
    expect(await PinHasher.verify('4822', secret), isFalse);
  });

  test('same PIN gets different salts', () async {
    final a = await PinHasher.create('123456', iterations: 1000);
    final b = await PinHasher.create('123456', iterations: 1000);
    expect(a.hash, isNot(b.hash));
  });

  test('only 4 or 6 digits are accepted', () {
    expect(PinHasher.isValidFormat('1234'), isTrue);
    expect(PinHasher.isValidFormat('123456'), isTrue);
    expect(PinHasher.isValidFormat('12345'), isFalse);
    expect(PinHasher.isValidFormat('12a4'), isFalse);
  });

  test('lockout backs off after five failures', () {
    expect(PinLockout.waitAfter(4), Duration.zero);
    expect(PinLockout.waitAfter(5), const Duration(seconds: 30));
    expect(PinLockout.waitAfter(6), const Duration(minutes: 1));
    expect(PinLockout.waitAfter(30), const Duration(hours: 1));
  });
}
