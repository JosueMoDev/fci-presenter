import 'package:flutter/painting.dart';

enum OutputBackgroundStyle {
  purple('Morado', [Color(0xFF14213D), Color(0xFF5B2A86)]),
  night('Noche', [Color(0xFF050B18), Color(0xFF12405A)]),
  sunset('Atardecer', [Color(0xFF2B1240), Color(0xFFA8502F)]),
  black('Negro', [Color(0xFF000000), Color(0xFF000000)]);

  new(this.label, this._colors);

  final String label;
  final List<Color> _colors;

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: _colors,
  );
}
