import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the app bundles the icon font', (tester) async {
    final manifest = await tester.runAsync(
      () => rootBundle.loadString('FontManifest.json'),
    );

    expect(manifest, contains('MaterialIcons'));
  });
}
