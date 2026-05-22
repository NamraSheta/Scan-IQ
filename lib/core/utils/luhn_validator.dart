class LuhnValidator {
  static bool isValidCard(String cardNumber) {
    // Remove all non-digit characters
    String cleanNumber = cardNumber.replaceAll(RegExp(r'\D'), '');
    
    if (cleanNumber.isEmpty) return false;

    int sum = 0;
    bool isSecond = false;

    for (int i = cleanNumber.length - 1; i >= 0; i--) {
      int digit = int.parse(cleanNumber[i]);

      if (isSecond) {
        digit *= 2;
        if (digit > 9) {
          digit -= 9;
        }
      }
      sum += digit;
      isSecond = !isSecond;
    }
    
    return sum % 10 == 0;
  }
}
