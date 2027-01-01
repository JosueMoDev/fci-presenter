import 'package:core/core.dart';
import 'package:display/src/output_json.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object> _display(Map<String, Object> extra) => {
  'id': 'a',
  'name': 'Pantalla',
  'width': 1920,
  'height': 1080,
  'hasOperator': false,
  'isBuiltIn': false,
  ...extra,
};

Output _read(Map<String, Object> extra) =>
    externalOutputsFromJson([_display(extra)]).single;

void main() {
  for (final (vendor, brand) in [
    (0x6B3, 'ASUS'),
    (0x610, 'Apple'),
    (0x10AC, 'Dell'),
    (0x1E6D, 'LG'),
    (0x4C2D, 'Samsung'),
    (0x4CA3, 'Epson'),
    (0x9D1, 'BenQ'),
  ]) {
    test('CA-05 the vendor code of $brand gives its name', () {
      expect(_read({'vendor': vendor}).brand, brand);
    });
  }

  test('CA-05 an unknown vendor has no brand', () {
    expect(_read({'vendor': 1}).brand, isNull);
  });

  test('CA-06 reads the connection only when it is known', () {
    for (final connection in OutputConnection.values) {
      expect(_read({'connection': connection.name}).connection, connection);
    }
    for (final unknown in ['', 'HDMI', 3]) {
      expect(_read({'connection': unknown}).connection, isNull);
    }
  });

  test('CA-09 only a tablet is read as a tablet', () {
    expect(_read({'isTablet': true}).device, OutputDevice.tablet);
    expect(_read({'isTablet': false}).device, OutputDevice.monitor);
  });

  test('CA-11 an output without details can still be used', () {
    final output = _read(const {});

    expect(output.brand, isNull);
    expect(output.device, OutputDevice.monitor);
  });

  test('CA-11 damaged details do not hide the output', () {
    final output = _read({'vendor': 'ASUS', 'isTablet': 3});

    expect(output.id, 'a');
    expect(output.brand, isNull);
    expect(output.device, OutputDevice.monitor);
  });
}
