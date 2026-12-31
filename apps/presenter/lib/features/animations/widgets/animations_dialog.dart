import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/animations/widgets/animation_option.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

Future<void> chooseAnimation(BuildContext context, WidgetRef ref) async {
  final switcher = ref.read(animationSwitchProvider.notifier);
  final chosen = await showDialog<OccasionAnimation>(
    context: context,
    builder: (_) =>
        AnimationsDialog(initial: ref.read(settingsProvider).animation),
  );
  if (chosen != null) await switcher.show(chosen);
}

class AnimationsDialog extends StatefulWidget {
  const new({required this.initial}) : super(key: const ValueKey('animations'));

  final OccasionAnimation initial;

  @override
  State<AnimationsDialog> createState() => _AnimationsDialogState();
}

class _AnimationsDialogState extends State<AnimationsDialog> {
  static const double _width = 860;
  static const double _minOptionWidth = 180;
  static const double _gap = 12;
  static const _maxColumns = 4;

  late OccasionAnimation _chosen = widget.initial;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: context.palette.panel,
    title: const Text('Animaciones'),
    content: SizedBox(
      width: _width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.medium,
        children: [
          Text(
            'Se mueven sobre el fondo y detrás del texto, hasta que las '
            'quites.',
            style: TextStyle(color: context.palette.mutedText),
          ),
          Flexible(child: LayoutBuilder(builder: _options)),
        ],
      ),
    ),
    actions: [
      OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _confirm, child: const Text('Poner')),
    ],
  );

  Widget _options(BuildContext context, BoxConstraints constraints) {
    final columns = (constraints.maxWidth / _minOptionWidth).floor().clamp(
      1,
      _maxColumns,
    );
    final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
    return FocusScope(
      autofocus: true,
      onKeyEvent: (_, event) => _onKeyEvent(event, columns),
      child: SingleChildScrollView(
        child: Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final animation in OccasionAnimation.values)
              SizedBox(
                width: width,
                child: AnimationOption(
                  animation: animation,
                  isChosen: animation == _chosen,
                  onChoose: () => setState(() => _chosen = animation),
                ),
              ),
          ],
        ),
      ),
    );
  }

  KeyEventResult _onKeyEvent(KeyEvent event, int columns) {
    if (event is KeyUpEvent || !KeyboardState.hasNoModifier) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
        _move(1);
      case LogicalKeyboardKey.arrowLeft:
        _move(-1);
      case LogicalKeyboardKey.arrowDown:
        _move(columns);
      case LogicalKeyboardKey.arrowUp:
        _move(-columns);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when FocusManager.instance.primaryFocus is FocusScopeNode:
        if (event is KeyDownEvent) _confirm();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _move(int step) {
    final next = _chosen.index + step;
    if (next < 0 || next >= OccasionAnimation.values.length) return;
    setState(() => _chosen = OccasionAnimation.values[next]);
  }

  void _confirm() => Navigator.of(context).pop(_chosen);
}
