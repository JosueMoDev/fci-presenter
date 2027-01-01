import 'dart:async';

import 'package:core/core.dart';
import 'package:display/src/electron/electron_display_gateway.dart';
import 'package:display/src/electron/electron_location_access.dart';
import 'package:display/src/electron/shell.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeShell implements Shell {
  final controller = StreamController<ShellMessage>.broadcast();
  final requests = <(String, Object?)>[];
  final answers = <String, Object?>{};

  @override
  Stream<ShellMessage> get messages => controller.stream;

  @override
  Future<Object?> request(String name, [Object? argument]) async {
    requests.add((name, argument));
    final answer = answers[name];
    if (answer is Exception) throw answer;
    return answer;
  }

  @override
  void send(String name, [Object? argument]) {}
}

Map<String, Object?> _display(String id, {bool isBuiltIn = false}) => {
  'id': id,
  'name': id,
  'width': 1920,
  'height': 1080,
  'hasOperator': isBuiltIn,
  'isBuiltIn': isBuiltIn,
};

void main() {
  late _FakeShell shell;
  late Map<String, String> texts;
  late ElectronDisplayGateway gateway;

  setUp(() {
    shell = _FakeShell();
    texts = {'a': 'uno', 'b': 'dos'};
    gateway = ElectronDisplayGateway(
      shell: shell,
      contentOf: (id) => {'text': texts[id]},
    );
  });

  tearDown(() => gateway.dispose());

  test('CA-05 ofrece solo las externas y avisa los cambios', () async {
    shell.answers['displays.list'] = [_display('a')];
    final found = <List<String>>[];
    gateway.outputs.listen(
      (outputs) => found.add([for (final output in outputs) output.id]),
    );
    await pumpEventQueue();
    shell.controller.add((
      name: 'displaysChanged',
      argument: [_display('iMac', isBuiltIn: true), _display('b')],
    ));
    await pumpEventQueue();
    expect(found, [
      ['a'],
      ['b'],
    ]);
  });

  test('CA-07 abre con su contenido y solo actualiza la que cambió', () async {
    expect(await gateway.open('a'), isTrue);
    expect(await gateway.open('b'), isTrue);
    shell.requests.clear();
    texts['b'] = 'tres';
    gateway
      ..refresh()
      ..refresh();
    expect(shell.requests, hasLength(1));
    final (name, argument) = shell.requests.single;
    expect(name, 'outputs.update');
    expect(argument, {
      'id': 'b',
      'content': {'text': 'tres'},
    });
  });

  test('CA-07 un cambio mientras abre también se envía', () async {
    final opening = gateway.open('a');
    texts['a'] = 'nuevo';
    gateway.refresh();
    await opening;
    expect(shell.requests.map((request) => request.$1), [
      'outputs.open',
      'outputs.update',
    ]);
  });

  test('CA-08 una que no abre se cierra y permite reintentar', () async {
    shell.answers['outputs.open'] = Exception('falla');
    expect(await gateway.open('a'), isFalse);
    expect(shell.requests.last, ('outputs.close', 'a'));
    shell.answers.remove('outputs.open');
    expect(await gateway.open('a'), isTrue);
  });

  test('CA-08 una cerrada ya no recibe cambios', () async {
    await gateway.open('a');
    expect(await gateway.close('a'), isTrue);
    shell.requests.clear();
    texts['a'] = 'otro';
    gateway.refresh();
    expect(shell.requests, isEmpty);
  });

  test('CA-09 usa la carpeta elegida o la inicial', () async {
    final access = ElectronLocationAccess(shell);
    shell.answers['folders.home'] = '/Users/iglesia';
    expect(
      await access.open(null),
      const AssetLocation(path: '/Users/iglesia/dev'),
    );
    expect(await access.choose(), isNull);
    shell.answers['folders.choose'] = '/fotos';
    expect(await access.choose(), const AssetLocation(path: '/fotos'));
  });
}
