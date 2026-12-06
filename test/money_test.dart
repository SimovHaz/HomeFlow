import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/core/utils/money.dart';

void main() {
  group('Money.parseMinor', () {
    test('parses whole and decimal amounts', () {
      expect(Money.parseMinor('12'), 1200);
      expect(Money.parseMinor('12.5'), 1250);
      expect(Money.parseMinor('12,05'), 1205);
      expect(Money.parseMinor(' 1 000,99 '), 100099);
    });

    test('rejects invalid or non-positive input', () {
      expect(Money.parseMinor(''), isNull);
      expect(Money.parseMinor('abc'), isNull);
      expect(Money.parseMinor('1.234'), isNull);
      expect(Money.parseMinor('0'), isNull);
      expect(Money.parseMinor('-5'), isNull);
    });
  });
}
