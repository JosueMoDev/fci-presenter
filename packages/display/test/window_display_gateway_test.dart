import 'dart:async';

import 'package:core/core.dart';
import 'package:display/display.dart';
import 'package:display/src/output_window.dart';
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

class _FakeWindow implements OutputWindow {
  new(this.viewId, this.calls, {this.closing});

  @override
  final int viewId;
  final List<String> calls;
  final Future<void>? closing;

  @override
  Future<void> close() async {
    calls.add('close $viewId');
    await closing;
  }
}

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

  group('025', () {
    final never = Completer<Never>().future;
    late List<String> calls;

    setUp(() {
      calls = [];
      messenger.setMockMethodCallHandler(_channel, (call) async {
        final arguments = call.arguments;
        final viewId = arguments is Map ? ' ${arguments['viewId']}' : '';
        calls.add('${call.method}$viewId');
        return call.method == 'displays' ? [_display('a')] : null;
      });
    });

    void useWindows(OutputWindowOpener openWindow) {
      gateway.dispose();
      gateway = WindowDisplayGateway(
        buildOutput: (_) => const SizedBox(),
        openWindow: openWindow,
      );
    }

    Future<bool?> resultAfter(
      WidgetTester tester,
      Future<bool> action,
      Duration wait,
    ) async {
      bool? result;
      unawaited(action.then((value) => result = value));
      await tester.pump();
      await tester.pump(wait);
      await tester.pump();
      return result;
    }

    testWidgets('CA-01 opening gives up after five seconds', (tester) async {
      useWindows((_) => never);
      final opening = gateway.open('a');

      expect(
        await resultAfter(tester, opening, const Duration(seconds: 4)),
        isNull,
      );
      expect(
        await resultAfter(tester, opening, const Duration(seconds: 1)),
        isFalse,
      );
    });

    testWidgets('CA-01 a window that cannot be placed is closed', (
      tester,
    ) async {
      useWindows((_) async => _FakeWindow(7, calls));
      messenger.setMockMethodCallHandler(_channel, (call) {
        calls.add(call.method);
        return call.method == 'present' ? never : Future.value();
      });

      final hasOpened = await resultAfter(
        tester,
        gateway.open('a'),
        const Duration(seconds: 5),
      );

      expect(hasOpened, isFalse);
      expect(calls, ['present', 'forget', 'close 7']);
    });

    testWidgets('CA-01 a window that does not close is destroyed', (
      tester,
    ) async {
      useWindows((_) async => _FakeWindow(7, calls, closing: never));
      expect(
        await resultAfter(tester, gateway.open('a'), Duration.zero),
        isTrue,
      );
      calls.clear();

      final hasClosed = await resultAfter(
        tester,
        gateway.close('a'),
        const Duration(seconds: 5),
      );

      expect(hasClosed, isFalse);
      expect(calls, ['forget 7', 'close 7', 'destroy 7']);
    });

    testWidgets('CA-03 an unexpected error is a failure', (tester) async {
      useWindows((_) => throw StateError('broken'));
      expect(
        await resultAfter(tester, gateway.open('a'), Duration.zero),
        isFalse,
      );
    });

    testWidgets('CA-04 a late window closes and the next try is the only one', (
      tester,
    ) async {
      final late = Completer<OutputWindow>();
      var attempts = 0;
      useWindows(
        (_) =>
            ++attempts == 1 ? late.future : Future.value(_FakeWindow(8, calls)),
      );
      await resultAfter(tester, gateway.open('a'), const Duration(seconds: 5));
      expect(
        await resultAfter(tester, gateway.open('a'), Duration.zero),
        isTrue,
      );
      calls.clear();

      late.complete(_FakeWindow(7, calls));
      await tester.pump();

      expect(calls, ['forget 7', 'close 7']);
      expect(
        await resultAfter(tester, gateway.close('a'), Duration.zero),
        isTrue,
      );
      expect(calls, ['forget 7', 'close 7', 'forget 8', 'close 8']);
    });

    test('CA-05 older windows close before the outputs appear', () async {
      expect(_ids(await gateway.outputs.first), ['a']);
      expect(calls, ['reset', 'displays']);
    });

    test('CA-05 the app starts even if they cannot be closed', () async {
      messenger.setMockMethodCallHandler(
        _channel,
        (call) async => call.method == 'displays'
            ? [_display('a')]
            : throw PlatformException(code: 'ERROR'),
      );

      expect(_ids(await gateway.outputs.first), ['a']);
    });
  });
}
