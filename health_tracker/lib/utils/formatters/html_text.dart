const _entities = {
  'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'", 'nbsp': ' ', 'ndash': '–', 'mdash': '—', //
  'times': '×', 'deg': '°', 'frac12': '½', 'euro': '€', 'auml': 'ä', 'ouml': 'ö', 'uuml': 'ü', //
  'Auml': 'Ä', 'Ouml': 'Ö', 'Uuml': 'Ü', 'szlig': 'ß', 'eacute': 'é', 'egrave': 'è', 'agrave': 'à',
};

/// Readable text from an HTML page; table cells are kept apart, rows and blocks on their own lines.
String htmlToText(String html) => html
    .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), ' ')
    .replaceAll(RegExp(r'<(script|style|noscript|svg|head)\b[^>]*>.*?</\1>', caseSensitive: false, dotAll: true), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(RegExp(r'</t[dh]>', caseSensitive: false), ' | ')
    .replaceAll(RegExp(r'<br\s*/?>|</(tr|p|div|li|h[1-6]|table|section|article)>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'<[^>]+>'), ' ')
    .replaceAllMapped(RegExp(r'&(#x?[0-9a-fA-F]+|\w+);'), (m) {
      final e = m[1]!;
      if (!e.startsWith('#')) return _entities[e] ?? m[0]!;
      final code = e.startsWith('#x') || e.startsWith('#X')
          ? int.tryParse(e.substring(2), radix: 16)
          : int.tryParse(e.substring(1));
      return code == null || code > 0x10FFFF ? m[0]! : String.fromCharCode(code);
    })
    .split('\n')
    .map((l) => l.replaceAll(RegExp(r'[ \t\u00A0]+'), ' ').trim().replaceFirst(RegExp(r'\s*\|$'), ''))
    .where((l) => l.isNotEmpty)
    .join('\n');
