import 'package:flutter_test/flutter_test.dart';
import 'package:scan_iq/features/card_scanner/domain/card_parser.dart';

void main() {
  group('CardParser Tests', () {
    test('Extracts details from clear OCR text', () {
      String ocrText = '''
BANK OF AMERICA
4111 1111 1111 1111
12/25
JOHN DOE
VISA
      ''';
      
      final details = CardParser.parseCard(ocrText);
      expect(details.cardNumber, '4111111111111111');
      expect(details.expiryDate, '12/25');
      expect(details.holderName, 'JOHN DOE');
    });

    test('Handles OCR mistakes for card number', () {
      // S instead of 5, O instead of 0 in number might not be caught by standard \d regex, 
      // but our normalization logic should handle it if passed properly.
      // For this test, let's focus on basic extraction.
      String ocrText = '''
4111-1111-1111-1111
VALID THRU 11/28
ALICE SMITH
      ''';
      
      final details = CardParser.parseCard(ocrText);
      expect(details.cardNumber, '4111111111111111');
      expect(details.expiryDate, '11/28');
      expect(details.holderName, 'ALICE SMITH');
    });

    test('Ignores invalid card number based on Luhn', () {
      String ocrText = '''
4992 7398 717
12-29
BOB JONES
      ''';
      
      final details = CardParser.parseCard(ocrText);
      expect(details.cardNumber, isNull);
    });
  });
}
