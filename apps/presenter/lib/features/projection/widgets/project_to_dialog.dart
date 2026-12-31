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

Future<ProjectionTarget?> askWhereToTurnOn(
  BuildContext context, {
  required String title,
}) => showDialog<ProjectionTarget>(
  context: context,
  barrierDismissible: false,
  builder: (_) => ProjectToDialog.turningOn(title: title),
);

class ProjectToDialog extends ConsumerStatefulWidget {
  const new({required this.title})
    : _turnsOn = false,
      super(key: const ValueKey('project-to'));

  const new turningOn({required this.title})
    : _turnsOn = true,
      super(key: const ValueKey('turn-on'));

  final bool _turnsOn;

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
      (before, outputs) => _forgetLost(
        before == null ? const [] : _offered(before),
        _offered(outputs),
      ),
    );
    final outputs = _offered(ref.watch(outputsProvider));
    return AlertDialog(
      backgroundColor: context.palette.panel,
      title: Text(widget._turnsOn ? '¿En qué pantalla?' : 'Proyectar en…'),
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
          onPressed: _canConfirm(outputs) ? () => _confirm(outputs) : null,
          child: Text(widget._turnsOn ? 'Encender y proyectar' : 'Proyectar'),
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
      for (final output in _options(outputs))
        TargetOption(
          output: output,
          isChosen:
              output?.id == _chosenIn(outputs) &&
              (_lostName == null || !widget._turnsOn),
          isTurningOn: widget._turnsOn,
          onChoose: () => _choose(output?.id),
        ),
      if (_lostName case final name?)
        Semantics(
          liveRegion: true,
          child: Text(
            '«$name» ${widget._turnsOn ? 'se desconectó' : 'ya no está '
                      'proyectando'}. Elige de nuevo dónde proyectar.',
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
        if (event is KeyDownEvent && _canConfirm(outputs)) _confirm(outputs);
      case LogicalKeyboardKey.escape when widget._turnsOn:
        if (event is KeyDownEvent) Navigator.of(context).pop();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _move(List<Output> outputs, int step) {
    final ids = [for (final output in _options(outputs)) output?.id];
    if (ids.isEmpty) return;
    final next = ids.indexOf(_chosenIn(outputs)) + step;
    _choose(ids[next.clamp(0, ids.length - 1)]);
  }

  void _choose(String? outputId) => setState(() {
    _chosenId = outputId;
    _lostName = null;
  });

  List<Output> _offered(OutputsState outputs) =>
      widget._turnsOn ? outputs.connected : outputs.projecting;

  List<Output?> _options(List<Output> outputs) => [
    if (!widget._turnsOn || outputs.length > 1) null,
    ...outputs,
  ];

  String? _chosenIn(List<Output> outputs) =>
      _chosenId ??
      (widget._turnsOn && outputs.length == 1 ? outputs.first.id : null);

  bool _canConfirm(List<Output> outputs) =>
      _lostName == null && _options(outputs).isNotEmpty;

  void _forgetLost(List<Output> before, List<Output> outputs) {
    final chosenId = _chosenIn(before);
    if (chosenId == null || outputs.any((output) => output.id == chosenId)) {
      return;
    }
    final lost = before.where((output) => output.id == chosenId).firstOrNull;
    setState(() {
      _chosenId = null;
      _lostName = lost?.name ?? 'La pantalla elegida';
    });
  }

  void _confirm(List<Output> outputs) =>
      Navigator.of(context).pop((outputId: _chosenIn(outputs)));
}
