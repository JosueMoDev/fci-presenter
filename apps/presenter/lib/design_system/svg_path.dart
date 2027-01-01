import 'dart:ui';

Path pathFromSvg(String data) {
  final path = Path();
  var position = Offset.zero;
  for (final command in RegExp('([MLHVCAZ])([^MLHVCAZ]*)').allMatches(data)) {
    final values = [
      for (final number in RegExp(r'-?[\d.]+').allMatches(command[2] ?? ''))
        double.parse(number[0] ?? ''),
    ];
    final target = switch (command[1]) {
      'H' => Offset(values.last, position.dy),
      'V' => Offset(position.dx, values.last),
      'Z' => position,
      _ => Offset(values[values.length - 2], values.last),
    };
    switch (command[1]) {
      case 'M':
        path.moveTo(target.dx, target.dy);
      case 'L' || 'H' || 'V':
        path.lineTo(target.dx, target.dy);
      case 'C':
        path.cubicTo(
          values[0],
          values[1],
          values[2],
          values[3],
          target.dx,
          target.dy,
        );
      case 'A':
        path.arcToPoint(
          target,
          radius: Radius.elliptical(values[0], values[1]),
          rotation: values[2],
          largeArc: values[3] == 1,
          clockwise: values[4] == 1,
        );
      case 'Z':
        path.close();
    }
    position = target;
  }
  return path;
}
