import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/bootstrap/asset_bible_files.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the public domain Bible comes with the app', () async {
    final files = AssetBibleFiles(rootBundle);

    expect(await files.names(), contains('rv1909.json'));
    expect(await files.read('rv1909.json'), isNotEmpty);
  });
}
