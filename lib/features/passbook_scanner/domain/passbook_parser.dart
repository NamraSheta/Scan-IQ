import '../../../core/utils/string_extensions.dart';
import 'bank_details.dart';

class PassbookParser {
  static BankDetails parsePassbook(String rawText) {
    String accNumber = _extractAccountNumber(rawText);
    String ifsc = _extractIfsc(rawText);
    String name = _extractAccountHolderName(rawText);

    return BankDetails(
      accountHolderName: name.isEmpty ? null : name,
      accountNumber: accNumber.isEmpty ? null : accNumber,
      ifscCode: ifsc.isEmpty ? null : ifsc,
    );
  }

  static String _extractAccountNumber(String text) {
    print('Raw Text: $text');
    final RegExp accRegex = RegExp(r'\b\d{9,18}\b');
    List<String> lines = text.split('\n');
    
    // First pass: Look near keywords
    for (int i = 0; i < lines.length; i++) {
      String upperLine = lines[i].toUpperCase();
      if (upperLine.contains(RegExp(r'A/C|ACC|ACCOUNT')) && !upperLine.contains('TYPE')) {
        // Check current line
        final match = accRegex.firstMatch(lines[i]);
        if (match != null) {
          return match.group(0)!;
        }
        // Check next line just in case OCR split them
        if (i + 1 < lines.length) {
          final nextMatch = accRegex.firstMatch(lines[i+1]);
          if (nextMatch != null) {
            return nextMatch.group(0)!;
          }
        }
        // Check previous line (often OCR reads values before labels if columnar)
        if (i - 1 >= 0) {
          final prevMatch = accRegex.firstMatch(lines[i-1]);
          if (prevMatch != null) {
            return prevMatch.group(0)!;
          }
        }
      }
    }
    
    // Fallback: return the first 10-18 digit number that isn't a Nominee/CIF/Phone
    // (10 to avoid 9-digit MICR)
    final RegExp strictAccRegex = RegExp(r'\b\d{10,18}\b');
    for (String line in lines) {
      String upperLine = line.toUpperCase();
      if (upperLine.contains('NOM') || 
          upperLine.contains('CIF') || 
          upperLine.contains('MICR') || 
          upperLine.contains('PHONE') || 
          upperLine.contains('PIN')) {
        continue;
      }
      final match = strictAccRegex.firstMatch(line);
      if (match != null) {
        return match.group(0)!;
      }
    }
    
    return '';
  }

  static String _extractIfsc(String text) {
    // Format: 4 letters, 0 (often misread as O), 6 letters/digits
    final RegExp ifscRegex = RegExp(r'\b[A-Z]{4}[0O][A-Z0-9]{6}\b');
    final match = ifscRegex.firstMatch(text.toUpperCase());
    if (match != null) {
      String ifsc = match.group(0)!;
      // Force the 5th character to be '0'
      return ifsc.substring(0, 4) + '0' + ifsc.substring(5);
    }
    return '';
  }

  static String _extractAccountHolderName(String text) {
    List<String> lines = text.split('\n');
    
    final ignoreWords = [
      'BANK', 'BRANCH', 'ACCOUNT', 'IFSC', 'MICR', 'ADDRESS', 
      'CIF', 'DATE', 'PHONE', 'MOBILE', 'NO', 'A/C', 'CODE', 'PASSBOOK',
      'CUSTOMER', 'MAIN', 'STREET', 'CONTINUATION', 'POLICE', 'STATION',
      'ROAD', 'FLOOR', 'APRT', 'FLT', 'BESIDE', 'OPP', 'NEAR', 'NAGAR',
      'DIST', 'TALUKA', 'COMPLEX', 'SHOP', 'BUILDING', 'SOCIETY', 'GUJARAT',
      'SURAT', 'MUMBAI', 'DELHI', 'CITY', 'STATE'
    ];

    // Attempt to find a line with "NAME" in it
    for (int i = 0; i < lines.length; i++) {
      String upperLine = lines[i].toUpperCase();
      if (upperLine.contains('NAME') && !upperLine.contains('BRANCH NAME') && !upperLine.contains('BANK NAME') && !upperLine.contains('NOMI')) {
        // If the name is on the same line
        String namePart = upperLine.replaceAll(RegExp(r'.*NAME[:\-]*\s*', caseSensitive: false), '').trim();
        namePart = namePart.split(RegExp(r'[^a-zA-Z\s\.]')).first.trim();
        if (namePart.length >= 3 && !ignoreWords.any((w) => namePart.contains(w))) {
          return namePart;
        }

        // Check previous lines (columnar)
        for (int j = i - 1; j >= 0 && j >= i - 3; j--) {
          String prevLine = lines[j].trim().toUpperCase();
          if (prevLine.isNotEmpty && !prevLine.contains(RegExp(r'[0-9]')) && !ignoreWords.any((w) => prevLine.contains(w))) {
            if (RegExp(r'^[A-Z\s\.\-]{5,}$').hasMatch(prevLine)) {
              return prevLine;
            }
          }
        }
        
        // Check next lines
        for (int j = i + 1; j < lines.length && j <= i + 3; j++) {
          String nextLine = lines[j].trim().toUpperCase();
          if (nextLine.isNotEmpty && !nextLine.contains(RegExp(r'[0-9]')) && !ignoreWords.any((w) => nextLine.contains(w))) {
            if (RegExp(r'^[A-Z\s\.\-]{5,}$').hasMatch(nextLine)) {
              return nextLine;
            }
          }
        }
      }
    }

    // Fallback: look for Mr/Mrs/Ms
    for (String line in lines) {
      String upperLine = line.toUpperCase();
      if (upperLine.startsWith('MR ') || upperLine.startsWith('MR.') ||
          upperLine.startsWith('MRS') || upperLine.startsWith('MS ') ||
          upperLine.startsWith('MS.')) {
        return line.split(RegExp(r'[^a-zA-Z\s\.]')).first.trim();
      }
    }

    // Secondary fallback: Just find a likely name string (first all caps alphabet string)
    for (String line in lines) {
      String cleanLine = line.trim();
      if (cleanLine.isEmpty) continue;
      if (cleanLine.contains(RegExp(r'[0-9]'))) continue;
      
      bool containsIgnoreWord = ignoreWords.any((word) => 
          cleanLine.toUpperCase().split(' ').contains(word) || cleanLine.toUpperCase().contains(word));
      if (containsIgnoreWord) continue;
      
      if (RegExp(r'^[A-Z\s\.\-]{5,}$').hasMatch(cleanLine)) {
        return cleanLine;
      }
    }

    return '';
  }
}
