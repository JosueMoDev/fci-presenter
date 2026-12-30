import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('CA-11 the text can be white, cream or lilac', () {
    expect(TextTone.values.map((tone) => tone.name), [
      'white',
      'cream',
      'lilac',
    ]);
  });

  test('CA-12 a saved left becomes centered', () {
    expect(
      AppSettings.fromJson(const {
        'theme': {'tone': 'cream', 'placement': 'left'},
      }),
      const AppSettings(theme: ProjectionTheme(tone: TextTone.cream)),
    );
  });

  test('CA-12 a saved yellow becomes white and the rest is kept', () {
    expect(
      AppSettings.fromJson(const {
        'defaultVersionId': 'NTV',
        'theme': {'family': 'serif', 'tone': 'yellow', 'hasShadow': true},
        'appearance': 'light',
      }),
      const AppSettings(
        defaultVersionId: 'NTV',
        theme: ProjectionTheme(family: TextFamily.serif, hasShadow: true),
        appearance: Appearance.light,
      ),
    );
  });
}
