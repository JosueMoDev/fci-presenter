import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/widgets/target_option.dart';

typedef ProjectionTarget = ({String? outputId});

Future<ProjectionTarget?> askWhereToProject(
  BuildContext context, {
  required String title,
}) => showDialog<ProjectionTarget>(
  context: context,
  builder: (_) => ProjectToDialog(title: title),
);

class ProjectToDialog extends ConsumerStatefulWidget {
  const new({required this.title}) : super(key: const ValueKey('project-to'));

  final String title;

  @override
  ConsumerState<ProjectToDialog> createState() => _ProjectToDialogState();
}

class _ProjectToDialogState extends ConsumerState<ProjectToDialog> {
  static const double _width = 420;

  String? _chosenId;
  String? _lostName;

  @override
  Widget build(BuildContext context) {
    ref.listen(
      outputsProvider,
      (before, outputs) => _forgetLost(before?.projecting, outputs.projecting),
    );
    final outputs = ref.watch(outputsProvider).projecting;
    return AlertDialog(
      backgroundColor: context.palette.panel,
      title: const Text('Proyectar en…'),
      content: FocusScope(
        autofocus: true,
        onKeyEvent: (_, event) => _onKeyEvent(event, outputs),
        child: SizedBox(
          width: _width,
          child: SingleChildScrollView(child: _content(outputs)),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _lostName == null ? _confirm : null,
          child: const Text('Proyectar'),
        ),
      ],
    );
  }

  Widget _content(List<Output> outputs) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: Spacing.small,
    children: [
      Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      for (final output in [null, ...outputs])
        TargetOption(
          output: output,
          isChosen: output?.id == _chosenId,
          onChoose: () => _choose(output?.id),
        ),
      if (_lostName case final name?)
        Semantics(
          liveRegion: true,
          child: Text(
            '«$name» ya no está proyectando. Elige de nuevo dónde proyectar.',
          ),
        ),
    ],
  );

  KeyEventResult _onKeyEvent(KeyEvent event, List<Output> outputs) {
    if (event is KeyUpEvent || !KeyboardState.hasNoModifier) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(outputs, 1);
      case LogicalKeyboardKey.arrowUp:
        _move(outputs, -1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when FocusManager.instance.primaryFocus is FocusScopeNode:
        if (event is KeyDownEvent && _lostName == null) _confirm();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _move(List<Output> outputs, int step) {
    final ids = [null, for (final output in outputs) output.id];
    final next = ids.indexOf(_chosenId) + step;
    _choose(ids[next.clamp(0, ids.length - 1)]);
  }

  void _choose(String? outputId) => setState(() {
    _chosenId = outputId;
    _lostName = null;
  });

  void _forgetLost(List<Output>? before, List<Output> outputs) {
    if (_chosenId == null || outputs.any((output) => output.id == _chosenId)) {
      return;
    }
    final lost = before?.where((output) => output.id == _chosenId).firstOrNull;
    setState(() {
      _chosenId = null;
      _lostName = lost?.name ?? 'La pantalla elegida';
    });
  }

  void _confirm() => Navigator.of(context).pop((outputId: _chosenId));
}
