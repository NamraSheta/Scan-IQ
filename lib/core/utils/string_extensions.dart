extension StringOcrExtensions on String {
  String normalizeOcrMistakes() {
    return replaceAll('O', '0')
        .replaceAll('I', '1')
        .replaceAll('l', '1')
        .replaceAll('S', '5')
        .replaceAll('Z', '2')
        .replaceAll('B', '8');
  }
}
