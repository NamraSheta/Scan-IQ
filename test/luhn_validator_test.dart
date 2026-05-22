import 'package:flutter_test/flutter_test.dart';
import 'package:scan_iq/core/utils/luhn_validator.dart';

void main() {
  group('LuhnValidator Tests', () {
    test('Valid card number returns true', () {
      expect(LuhnValidator.isValidCard('49927398716'), isTrue); // Sample known valid luhn
      expect(LuhnValidator.isValidCard('79927398713'), isTrue);
    });

    test('Invalid card number returns false', () {
      expect(LuhnValidator.isValidCard('49927398717'), isFalse);
    });

    test('Handles spaces and dashes', () {
      expect(LuhnValidator.isValidCard('4992-7398-716'), isTrue);
      expect(LuhnValidator.isValidCard('4992 7398 716'), isTrue);
    });
    
    test('Empty string returns false', () {
      expect(LuhnValidator.isValidCard(''), isFalse);
    });
  });
}
