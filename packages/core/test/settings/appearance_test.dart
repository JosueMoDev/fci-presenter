import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('CA-04 the appearance survives being saved', () {
    for (final appearance in Appearance.values) {
      final settings = AppSettings(appearance: appearance);

      expect(AppSettings.fromJson(settings.toJson()), settings);
    }
  });

  test('CA-09 older settings are kept and follow the computer', () {
    const older = {
      'defaultVersionId': 'NTV',
      'theme': {'tone': 'cream'},
      'assetLocation': {'path': '/usb', 'permission': 'abc'},
    };
    const expected = AppSettings(
      defaultVersionId: 'NTV',
      theme: ProjectionTheme(tone: TextTone.cream),
      assetLocation: AssetLocation(path: '/usb', permission: 'abc'),
    );

    expect(AppSettings.fromJson(older), expected);
    expect(
      AppSettings.fromJson(const {...older, 'appearance': 'sepia'}),
      expected,
    );
  });
}
