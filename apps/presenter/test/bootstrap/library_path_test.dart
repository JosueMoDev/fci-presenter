import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/bootstrap/library_path.dart';

void main() {
  test('uses the data folder of each system', () {
    const environment = {'HOME': '/home/ana', 'APPDATA': r'C:\Data'};

    expect(
      libraryPath(operatingSystem: 'macos', environment: environment),
      '/home/ana/Library/Application Support/FCI Presenter/library.sqlite',
    );
    expect(
      libraryPath(operatingSystem: 'windows', environment: environment),
      r'C:\Data\FCI Presenter\library.sqlite',
    );
    expect(
      libraryPath(operatingSystem: 'linux', environment: environment),
      '/home/ana/.local/share/fci-presenter/library.sqlite',
    );
  });
}
