String normalizeCity(String input) {
  final s = input.trim().toLowerCase();

  // Basic transliteration for common Balkan diacritics (extend if needed)
  const map = {
    'č': 'c',
    'ć': 'c',
    'š': 's',
    'đ': 'dj',
    'ž': 'z',
    'ë': 'e',
    'á': 'a',
    'à': 'a',
    'é': 'e',
    'è': 'e',
    'í': 'i',
    'ì': 'i',
    'ó': 'o',
    'ò': 'o',
    'ú': 'u',
    'ù': 'u',
  };

  final buf = StringBuffer();
  for (final ch in s.split('')) {
    buf.write(map[ch] ?? ch);
  }

  // Replace spaces with underscore (safe for routing keys), remove other weird chars
  return buf
      .toString()
      .replaceAll(RegExp(r'\s+'), '_')
      .replaceAll(RegExp(r'[^a-z0-9_]+'), '');
}
