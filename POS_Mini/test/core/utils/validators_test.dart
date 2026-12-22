import 'package:flutter_test/flutter_test.dart';
import 'package:pos_mini/core/utils/validators.dart';

void main() {
  group('Validators.mobile', () {
    test('accepts exactly 10 digits', () {
      expect(Validators.mobile('9876543210'), isNull);
    });

    test('rejects empty, short, long and non-digits', () {
      expect(Validators.mobile(''), isNotNull);
      expect(Validators.mobile('98765'), isNotNull);
      expect(Validators.mobile('98765432101'), isNotNull);
      expect(Validators.mobile('98765abcde'), isNotNull);
    });
  });

  group('Validators.pin', () {
    test('accepts 4 to 6 digits', () {
      expect(Validators.pin('1234'), isNull);
      expect(Validators.pin('12345'), isNull);
      expect(Validators.pin('123456'), isNull);
    });

    test('rejects too short, too long and non-digits', () {
      expect(Validators.pin(''), isNotNull);
      expect(Validators.pin('123'), isNotNull);
      expect(Validators.pin('1234567'), isNotNull);
      expect(Validators.pin('12a4'), isNotNull);
    });
  });
}
