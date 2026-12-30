import 'package:core/core.dart';
import 'package:test/test.dart';

const _settings = AppSettings(
  defaultVersionId: 'NTV',
  theme: ProjectionTheme(
    family: TextFamily.serif,
    thickness: TextThickness.bold,
    scale: TextScale.small,
    tone: TextTone.lilac,
    placement: TextPlacement.justified,
    hasShadow: true,
  ),
  assetLocation: AssetLocation(path: '/usb', permission: 'abc'),
);

void main() {
  test('CA-11 the settings survive being saved', () {
    expect(AppSettings.fromJson(_settings.toJson()), _settings);
    expect(
      AppSettings.fromJson(const AppSettings().toJson()),
      const AppSettings(),
    );
  });

  test('CA-12 unknown values fall back without losing the others', () {
    expect(
      AppSettings.fromJson(const {
        'defaultVersionId': 7,
        'theme': {'family': 'gothic', 'tone': 'cream', 'hasShadow': 'yes'},
      }),
      const AppSettings(theme: ProjectionTheme(tone: TextTone.cream)),
    );
    expect(AppSettings.fromJson(const {'theme': 3}), const AppSettings());
  });
}
