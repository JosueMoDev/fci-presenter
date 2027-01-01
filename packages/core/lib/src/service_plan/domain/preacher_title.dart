enum PreacherTitle {
  brother('Hermano'),
  sister('Hermana'),
  pastor('Pastor'),
  womanPastor('Pastora');

  new(this.label);

  final String label;

  static final _written = RegExp(
    '^(hermano|hermana|hno|hna|hrno|hrna|hrn|pastor|pastora|pra|pr)'
    r'(?:\.\s*|\s+)(?=\S)',
    caseSensitive: false,
  );

  static ({PreacherTitle? title, String name}) separate(String written) {
    final match = _written.firstMatch(written.trim());
    if (match == null) return (title: null, name: written);
    return (
      title: switch (match.group(1)?.toLowerCase()) {
        'hermana' || 'hna' || 'hrna' => sister,
        'pastor' || 'pr' => pastor,
        'pastora' || 'pra' => womanPastor,
        _ => brother,
      },
      name: written.trim().substring(match.end),
    );
  }
}
