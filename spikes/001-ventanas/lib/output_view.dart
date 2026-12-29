import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:windows_spike/spike_controller.dart';

class OutputView extends StatelessWidget {
  const new({required this.live, super.key});

  final ValueListenable<int?> live;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF14213D), Color(0xFF5B2A86)],
                ),
              ),
            ),
          ),
          RepaintBoundary(
            child: ValueListenableBuilder(
              valueListenable: live,
              builder: (context, index, _) => FractionallySizedBox(
                widthFactor: 0.9,
                heightFactor: 0.8,
                child: index == null
                    ? null
                    : FittedBox(
                        child: Text(
                          sampleLines[index],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFFFFF),
                            fontSize: 64,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
