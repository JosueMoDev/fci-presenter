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
  test('023 CA-09 the text sizes survive being saved', () {
    final settings = _settings.copyWith(
      outputTextSizes: const {
        'monitor': OutputTextSize.eighty,
        'tablet': OutputTextSize.oneHundredTwenty,
      },
    );

    final saved = AppSettings.fromJson(settings.toJson());

    expect(saved, settings);
    expect(saved.textSizeOf('monitor'), OutputTextSize.eighty);
    expect(saved.textSizeOf('tablet'), OutputTextSize.oneHundredTwenty);
  });

  test('042 CA-08 the chosen animation survives being saved', () {
    final settings = _settings.copyWith(animation: OccasionAnimation.stars);
    final damaged = {...settings.toJson(), 'animation': 'claps'};

    expect(AppSettings.fromJson(settings.toJson()), settings);
    expect(AppSettings.fromJson(damaged).animation, OccasionAnimation.confetti);
  });

  test('023 a new output starts at its normal size', () {
    expect(const AppSettings().textSizeOf('new'), OutputTextSize.normal);
    expect(OutputTextSize.values.map((size) => size.percent), [
      70,
      80,
      90,
      100,
      110,
      120,
      130,
    ]);
  });

  test('023 CA-10 settings saved before this feature lose nothing', () {
    final before = {..._settings.toJson()}..remove('outputTextSizes');

    expect(AppSettings.fromJson(before), _settings);
  });

  test('023 CA-10 a damaged size is normal and keeps the others', () {
    final settings = AppSettings.fromJson({
      ..._settings.toJson(),
      'outputTextSizes': const {
        'text': 'big',
        'unknown': 75,
        'zero': 0,
        'removed': 60,
        'missing': null,
        'monitor': 80,
      },
    });

    for (final id in ['text', 'unknown', 'zero', 'removed', 'missing']) {
      expect(settings.textSizeOf(id), OutputTextSize.normal);
    }
    expect(settings.textSizeOf('monitor'), OutputTextSize.eighty);
    expect(settings.theme, _settings.theme);
    expect(
      AppSettings.fromJson({..._settings.toJson(), 'outputTextSizes': 3}),
      _settings,
    );
  });

  test('024 CA-09 the shades survive being saved', () {
    final settings = _settings.copyWith(
      outputTextSizes: const {'monitor': OutputTextSize.eighty},
      outputImageShades: const {'monitor': ImageShade.half},
    );

    final saved = AppSettings.fromJson(settings.toJson());

    expect(saved, settings);
    expect(saved.imageShadeOf('monitor'), ImageShade.half);
    expect(saved.imageShadeOf('new'), ImageShade.full);
    expect(ImageShade.values.map((shade) => shade.percent), [25, 50, 75, 100]);
  });

  test('024 CA-10 older or damaged shades are full and lose nothing', () {
    final before = {..._settings.toJson()}..remove('outputImageShades');
    expect(AppSettings.fromJson(before), _settings);

    final settings = AppSettings.fromJson({
      ..._settings.toJson(),
      'outputTextSizes': const {'monitor': 80},
      'outputImageShades': const {
        'text': 'dark',
        'unknown': 40,
        'zero': 0,
        'missing': null,
        'monitor': 25,
      },
    });
    for (final id in ['text', 'unknown', 'zero', 'missing']) {
      expect(settings.imageShadeOf(id), ImageShade.full);
    }
    expect(settings.imageShadeOf('monitor'), ImageShade.quarter);
    expect(settings.textSizeOf('monitor'), OutputTextSize.eighty);
    expect(
      AppSettings.fromJson({..._settings.toJson(), 'outputImageShades': 3}),
      _settings,
    );
  });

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
