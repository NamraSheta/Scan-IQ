import 'package:flutter_test/flutter_test.dart';
import 'package:scan_iq/features/passbook_scanner/domain/passbook_parser.dart';

void main() {
  group('PassbookParser Tests', () {
    test('Extracts details from clean OCR text', () {
      String ocrText = '''
STATE BANK OF INDIA
Branch: MAIN BRANCH
A/C No: 31234567890
IFSC Code: SBIN0001234
Name: RAHUL SHARMA
      ''';
      
      final details = PassbookParser.parsePassbook(ocrText);
      expect(details.accountNumber, '31234567890');
      expect(details.ifscCode, 'SBIN0001234');
      expect(details.accountHolderName, 'RAHUL SHARMA');
    });

    test('Handles messy OCR text with no explicit labels', () {
      String ocrText = '''
HDFC BANK
MAIN STREET
9876543210123
HDFC0004321
SNEHA GUPTA
      ''';
      
      final details = PassbookParser.parsePassbook(ocrText);
      expect(details.accountNumber, '9876543210123');
      expect(details.ifscCode, 'HDFC0004321');
      // "SNEHA GUPTA" is all caps alphabet string, should be picked up as name
      expect(details.accountHolderName, 'SNEHA GUPTA');
    });
  });
}
