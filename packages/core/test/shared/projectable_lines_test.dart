import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('a blank line separates the projectable lines', () {
    expect(projectableLines('Primera\nSegunda\n\nTercera'), [
      'Primera\nSegunda',
      'Tercera',
    ]);
  });

  test('pasted text with Windows breaks, spaces and extra blanks', () {
    expect(projectableLines('\n\n Uno \r\nDos\r\n \t\r\n\r\n\r\nTres \n\n'), [
      'Uno\nDos',
      'Tres',
    ]);
  });

  test('a text without content has no lines', () {
    expect(projectableLines(' \n\n '), isEmpty);
  });
}
