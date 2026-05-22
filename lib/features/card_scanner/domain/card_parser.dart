import '../../../core/utils/luhn_validator.dart';
import '../../../core/utils/string_extensions.dart';
import 'card_details.dart';

class CardParser {
  static CardDetails parseCard(String rawText) {
    String number = _extractCardNumber(rawText);
    String expiry = _extractExpiry(rawText);
    String name = _extractName(rawText);

    return CardDetails(
      cardNumber: number.isEmpty ? null : number,
      expiryDate: expiry.isEmpty ? null : expiry,
      holderName: name.isEmpty ? null : name,
    );
  }

  static String _extractCardNumber(String rawText) {
    print('Raw Text: $rawText');
    // Look for 12 to 19 digit numbers, allowing spaces or dashes (12 because OCR might miss 4 digits over holograms)
    final RegExp cardRegex = RegExp(r'(?:\d[ -]*?){12,19}');
    
    String normalizedText = rawText.normalizeOcrMistakes();
    String? bestPartialMatch;
    
    // Process line by line or on the whole text to find potential numbers
    final matches = cardRegex.allMatches(rawText);
    for (final match in matches) {
      String potentialNumber = match.group(0)!;
      potentialNumber = potentialNumber.replaceAll(RegExp(r'[^0-9]'), '');
      
      if (potentialNumber.length >= 12 && potentialNumber.length <= 19) {
        if (LuhnValidator.isValidCard(potentialNumber)) {
          return potentialNumber;
        } else {
          if (bestPartialMatch == null || potentialNumber.length > bestPartialMatch.length) {
            bestPartialMatch = potentialNumber;
          }
        }
      }
    }

    final normalizedMatches = cardRegex.allMatches(normalizedText);
    for (final match in normalizedMatches) {
      String potentialNumber = match.group(0)!.replaceAll(RegExp(r'[^0-9]'), '');
      if (potentialNumber.length >= 12 && potentialNumber.length <= 19) {
        if (LuhnValidator.isValidCard(potentialNumber)) {
          return potentialNumber;
        } else {
          if (bestPartialMatch == null || potentialNumber.length > bestPartialMatch.length) {
            bestPartialMatch = potentialNumber;
          }
        }
      }
    }

    // Secondary fallback: analyze line by line for lines that are predominantly digits
    // This handles cases where OCR hallucinates a random letter inside the number (e.g., '4029 8511u3018920')
    for (String line in rawText.split('\n')) {
      String cleanLine = line.trim();
      if (cleanLine.isEmpty) continue;
      
      int digitCount = cleanLine.replaceAll(RegExp(r'[^0-9]'), '').length;
      int charCount = cleanLine.replaceAll(RegExp(r'\s'), '').length;
      
      // If > 70% of non-space characters are digits, and we have enough digits
      if (charCount > 0 && (digitCount / charCount) > 0.7 && digitCount >= 12 && digitCount <= 19) {
        String potentialNumber = cleanLine.replaceAll(RegExp(r'[^0-9]'), '');
        if (LuhnValidator.isValidCard(potentialNumber)) {
          return potentialNumber;
        } else {
          if (bestPartialMatch == null || potentialNumber.length > bestPartialMatch.length) {
            bestPartialMatch = potentialNumber;
          }
        }
      }
    }
    
    // Fallback: If OCR missed digits (e.g. over a hologram), return the best partial match
    // so the user can manually correct it instead of just failing.
    return bestPartialMatch ?? '';
  }

  static String _extractExpiry(String rawText) {
    // Matches 12/25, 12-25, 1225, 12 / 25
    final RegExp expiryRegex = RegExp(r'\b(0[1-9]|1[0-2])[\s\-/]*([0-9]{2})\b');
    final matches = expiryRegex.allMatches(rawText);
    
    for (final match in matches) {
      String month = match.group(1)!;
      String year = match.group(2)!;
      int yearInt = int.tryParse(year) ?? 0;
      if (yearInt >= 20 && yearInt <= 50) {
        return '$month/$year';
      }
    }
    
    // Normalize O to 0 to handle things like tOO728 -> t00728 -> 0728
    String normalized = rawText.replaceAll('O', '0').replaceAll('o', '0');
    final normMatches = expiryRegex.allMatches(normalized);
    for (final match in normMatches) {
      String month = match.group(1)!;
      String year = match.group(2)!;
      int yearInt = int.tryParse(year) ?? 0;
      if (yearInt >= 20 && yearInt <= 50) {
        return '$month/$year';
      }
    }

    // Try a compact match without word boundaries for cases like "t00728"
    final RegExp compactExpiryRegex = RegExp(r'(0[1-9]|1[0-2])([0-9]{2})');
    final compactMatches = compactExpiryRegex.allMatches(normalized);
    for (final match in compactMatches) {
      String month = match.group(1)!;
      String year = match.group(2)!;
      int yearInt = int.tryParse(year) ?? 0;
      if (yearInt >= 20 && yearInt <= 50) {
        return '$month/$year';
      }
    }

    return '';
  }

  static String _extractName(String rawText) {
    List<String> lines = rawText.split('\n');
    
    // Common labels to ignore
    final ignoreWords = [
      'VALID', 'THRU', 'CARD', 'EXPIRES', 'MONTH', 'YEAR', 'BANK',
      'CREDIT', 'DEBIT', 'VISA', 'MASTERCARD', 'RUPAY', 'MEMBER', 'SINCE',
      'INTERNATIONAL', 'DOMESTIC', 'PLATINUM', 'GOLD', 'CLASSIC', 'SIGNATURE'
    ];

    for (String line in lines) {
      String cleanLine = line.trim();
      
      // A name usually has at least two words, only alphabets and spaces, all caps mostly
      if (cleanLine.isEmpty) continue;
      
      // Check if line contains numbers
      if (cleanLine.contains(RegExp(r'[0-9]'))) continue;
      
      // Check if line contains any ignore word
      bool containsIgnoreWord = ignoreWords.any((word) => 
          cleanLine.toUpperCase().contains(word));
      
      if (containsIgnoreWord) continue;
      
      // Match typical name format: Only letters and spaces, at least 4 characters
      if (RegExp(r'^[a-zA-Z\s]{4,}$').hasMatch(cleanLine)) {
        // Names are usually upper case in cards. Heuristic: if it's all caps, it's highly likely a name.
        if (cleanLine == cleanLine.toUpperCase()) {
           return cleanLine;
        }
      }
    }
    
    // If no perfect match found, try returning the first alphabetical string > 5 chars without ignore words
    for (String line in lines) {
      String cleanLine = line.trim();
      if (cleanLine.contains(RegExp(r'[0-9]'))) continue;
      bool containsIgnoreWord = ignoreWords.any((word) => cleanLine.toUpperCase().contains(word));
      if (containsIgnoreWord) continue;
      
      if (RegExp(r'^[a-zA-Z\s]{5,}$').hasMatch(cleanLine)) {
        return cleanLine;
      }
    }

    return '';
  }
}
