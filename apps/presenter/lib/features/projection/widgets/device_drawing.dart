import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';

class DeviceDrawing extends StatelessWidget {
  const new({
    required this.device,
    required this.aspectRatio,
    required this.child,
    super.key,
  });

  static const _maxScreen = BoxConstraints(maxWidth: 236, maxHeight: 148);
  static const _bezel = Color(0xFF050608);
  static const _shadow = BoxShadow(
    color: Color(0x40000000),
    blurRadius: 16,
    offset: Offset(0, 6),
  );
  static const _neckSize = Size(36, 16);
  static const _baseSize = Size(96, 5);
  static const _neckColor = Color(0xFF3A3F4A);
  static const _baseColor = Color(0xFF565C68);
  static const _frameColor = Color(0xFF4A505C);

  final OutputDevice device;
  final double aspectRatio;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (device) {
    OutputDevice.monitor => Column(
      key: const ValueKey('drawing-monitor'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _screen(bezel: 7, outerRadius: 9, innerRadius: 2),
        _stand(_neckSize, _neckColor),
        _stand(_baseSize, _baseColor, topRadius: 3),
      ],
    ),
    OutputDevice.tablet => KeyedSubtree(
      key: const ValueKey('drawing-tablet'),
      child: _screen(bezel: 10, outerRadius: 17, innerRadius: 7),
    ),
  };

  Widget _screen({
    required double bezel,
    required double outerRadius,
    required double innerRadius,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: _bezel,
      borderRadius: BorderRadius.circular(outerRadius),
      border: Border.all(color: _frameColor),
      boxShadow: const [_shadow],
    ),
    child: Padding(
      padding: EdgeInsets.all(bezel),
      child: ConstrainedBox(
        constraints: _maxScreen,
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(innerRadius),
            child: child,
          ),
        ),
      ),
    ),
  );

  Widget _stand(Size size, Color color, {double topRadius = 0}) =>
      SizedBox.fromSize(
        size: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(topRadius),
            ),
          ),
        ),
      );
}
