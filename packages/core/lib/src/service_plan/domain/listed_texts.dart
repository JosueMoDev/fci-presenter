final _marker = RegExp(
  r'^(?:(?:punto\s+)?\d{1,2}\s*(?:[.)](?!\d)|[:\-–—](?=\s|$))|[•·▪◦‣●○*\-–—])\s*',
  caseSensitive: false,
);

List<String> listedTextsIn(String written) => [
  for (final line in written.split(RegExp(r'[\r\n]+')))
    if (line.trim().replaceFirst(_marker, '') case final text
        when text.isNotEmpty)
      text,
];
