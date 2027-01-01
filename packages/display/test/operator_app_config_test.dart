import 'package:display/src/operator_app_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiview_desktop/multiview_desktop.dart';

void main() {
  test('CA-01 the main window asks for its title bar and buttons', () {
    final options = operatorAppConfig(
      title: 'FCI PRESENTER',
      confirmClose: () async => true,
    ).mainWindowOptions;

    expect(options.title, 'FCI PRESENTER');
    expect(options.titleBarStyle, TitleBarStyle.normal);
    expect(options.windowButtonVisibility, isTrue);
  });

  test('CA-07 quitting asks the app first', () async {
    for (final answer in [true, false]) {
      final config = operatorAppConfig(
        title: 'FCI PRESENTER',
        confirmClose: () async => answer,
      );

      expect(await config.macosParams.onTerminate?.call(), answer);
    }
  });
}
