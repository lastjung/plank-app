class KoreanNumberConverter {
  static const List<String> _sinoKorean = [
    '영', '일', '이', '삼', '사', '오', '육', '칠', '팔', '구', '십'
  ];

  static String convert(int n) {
    if (n <= 10) return _sinoKorean[n];
    if (n < 20) return '십${n % 10 == 0 ? "" : _sinoKorean[n % 10]}';
    if (n < 100) {
      int tens = n ~/ 10;
      int units = n % 10;
      return '${_sinoKorean[tens]}십${units == 0 ? "" : _sinoKorean[units]}';
    }
    return n.toString(); // Fallback for very large numbers
  }
}
