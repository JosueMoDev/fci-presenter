import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  for (final (path, folder) in [
    ('/Users/a', '/Users/a/fci/assets'),
    ('/Volumes/USB/', '/Volumes/USB/fci/assets'),
    ('/', '/fci/assets'),
    ('/Users/a/fci', '/Users/a/fci/assets'),
    ('/Users/a/fci/assets', '/Users/a/fci/assets'),
    ('/Users/a/assets', '/Users/a/assets/fci/assets'),
  ]) {
    test('the folder of $path is $folder', () {
      expect(AssetLocation(path: path).folder, folder);
    });
  }
}
