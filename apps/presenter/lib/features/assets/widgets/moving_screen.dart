import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/startup/widgets/flame_view.dart';

typedef MoveAssets = Future<MoveOutcome> Function(
  void Function(double progress) onProgress,
);

Future<MoveOutcome> showMoving(BuildContext context, MoveAssets move) async {
  final outcome = await Navigator.of(context).push<MoveOutcome>(
    PageRouteBuilder(pageBuilder: (_, _, _) => MovingScreen(move: move)),
  );
  return outcome ?? MoveOutcome.failed;
}

class MovingScreen extends StatefulWidget {
  const new({required this.move, super.key});

  final MoveAssets move;

  @override
  State<MovingScreen> createState() => _MovingScreenState();
}

class _MovingScreenState extends State<MovingScreen> {
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_move());
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: FlameView(progress: _progress, label: 'Moviendo las imágenes'),
  );

  Future<void> _move() async {
    var outcome = MoveOutcome.failed;
    try {
      outcome = await widget.move(_advance);
      _advance(1);
      await Future<void>.delayed(FlameView.fillTime);
    } finally {
      if (mounted) Navigator.of(context).pop(outcome);
    }
  }

  void _advance(double progress) {
    if (mounted) setState(() => _progress = progress);
  }
}
