import 'package:core/core.dart';
import 'package:display/src/output_json.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the outputs sent by the system', () {
    final outputs = externalOutputsFromJson([
      {
        'id': 'a',
        'name': 'Proyector',
        'width': 1920,
        'height': 1080,
        'hasOperator': false,
        'isBuiltIn': false,
      },
      {'id': 'incompleta'},
    ]);

    expect(outputs, const [
      Output(id: 'a', name: 'Proyector', width: 1920, height: 1080),
    ]);
  });

  test('leaves out the built-in display of a laptop', () {
    Map<String, Object> display(String id, {required bool isBuiltIn}) => {
      'id': id,
      'name': id,
      'width': 1920,
      'height': 1080,
      'hasOperator': isBuiltIn,
      'isBuiltIn': isBuiltIn,
    };

    final outputs = externalOutputsFromJson([
      display('integrada', isBuiltIn: true),
      display('proyector', isBuiltIn: false),
    ]);

    expect(outputs.map((output) => output.id), ['proyector']);
  });

  test('returns no outputs when the data is not a list', () {
    expect(externalOutputsFromJson(null), isEmpty);
  });
}
