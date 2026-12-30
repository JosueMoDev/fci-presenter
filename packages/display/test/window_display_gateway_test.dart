import 'package:core/core.dart';
import 'package:display/display.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('display/outputs');

Map<String, Object> _display(String id) => {
  'id': id,
  'name': id,
  'width': 1920,
  'height': 1080,
  'hasOperator': false,
  'isBuiltIn': false,
};

List<String> _ids(List<Output> outputs) => [
  for (final output in outputs) output.id,
];

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late WindowDisplayGateway gateway;

  setUp(() {
    messenger.setMockMethodCallHandler(
      _channel,
      (call) async => call.method == 'displays' ? [_display('a')] : null,
    );
    gateway = WindowDisplayGateway(buildOutput: (_) => const SizedBox());
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(_channel, null);
    gateway.dispose();
  });

  Future<void> notifyDisplays(List<String> ids) =>
      messenger.handlePlatformMessage(
        _channel.name,
        _channel.codec.encodeMethodCall(
          MethodCall('displaysChanged', ids.map(_display).toList()),
        ),
        (_) {},
      );

  test('publishes the connected outputs and every change', () async {
    final published = <List<String>>[];
    final subscription = gateway.outputs.listen(
      (outputs) => published.add(_ids(outputs)),
    );
    await pumpEventQueue();

    await notifyDisplays(['a', 'b']);
    await notifyDisplays([]);
    await pumpEventQueue();

    expect(published, [
      ['a'],
      ['a', 'b'],
      <String>[],
    ]);
    await subscription.cancel();
  });

  test('publishes no outputs when the system fails', () async {
    messenger.setMockMethodCallHandler(
      _channel,
      (_) => throw PlatformException(code: 'ERROR'),
    );

    expect(await gateway.outputs.first, isEmpty);
  });

  test('reports a failure when the window cannot be created', () async {
    expect(await gateway.open('a'), isFalse);
  });

  test('closing an output that is not open succeeds', () async {
    expect(await gateway.close('a'), isTrue);
  });
}
