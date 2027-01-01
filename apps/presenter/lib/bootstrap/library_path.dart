String libraryPath({
  required String operatingSystem,
  required Map<String, String> environment,
}) {
  final home = environment['HOME'] ?? '.';
  return switch (operatingSystem) {
    'windows' =>
      '${environment['APPDATA'] ?? '.'}\\FCI Presenter\\library.sqlite',
    'macos' => '$home/Library/Application Support/FCI Presenter/library.sqlite',
    _ =>
      '${environment['XDG_DATA_HOME'] ?? '$home/.local/share'}'
          '/fci-presenter/library.sqlite',
  };
}
