import 'package:core/core.dart';
import 'package:display/display.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('display/folders');
  const access = NativeLocationAccess();
  const usb = AssetLocation(path: '/usb', permission: 'abc');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late Map<String, Object? Function(Object? arguments)> native;

  setUp(() {
    native = {};
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => native[call.method]?.call(call.arguments),
    );
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('CA-01 the default location is inside the home folder', () async {
    native['home'] = (_) => '/Users/iglesia';

    final location = await access.open(null);

    expect(location?.folder, '/Users/iglesia/dev/fci/assets');
  });

  test('CA-04 choosing gives the location, canceling gives nothing', () async {
    expect(await access.choose(), isNull);
    native['choose'] = (_) => {'path': '/usb', 'permission': 'abc'};
    expect(await access.choose(), usb);
    native['choose'] = (_) => throw PlatformException(code: 'NO_PERMISSION');
    expect(await access.choose(), isNull);
  });

  test('CA-05 opens a location with its permission, even if moved', () async {
    native['open'] = (permission) => permission == 'abc' ? '/moved' : null;

    expect((await access.open(usb))?.path, '/moved');
  });

  test('CA-07 a location without permission cannot be opened', () async {
    native['open'] = (_) => throw PlatformException(code: 'NO_PERMISSION');

    expect(await access.open(usb), isNull);
  });

  test('reveals a folder in the system', () async {
    native['reveal'] = (path) => path == '/usb';

    expect(await access.reveal('/usb'), isTrue);
    expect(await access.reveal('/other'), isFalse);
  });
}
