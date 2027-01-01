import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/help/help_groups.dart';
import 'package:presenter/features/library/library_section.dart';

Future<void> showKeyboardHelp(BuildContext context, LibrarySection section) =>
    showDialog(
      context: context,
      builder: (_) => KeyboardHelp(section: section),
    );

class KeyboardHelp extends StatelessWidget {
  const new({required this.section})
    : super(key: const ValueKey('keyboard-help'));

  static const _size = Size(640, 680);
  static const double _keysWidth = 150;

  final LibrarySection section;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: context.palette.panel,
    child: ConstrainedBox(
      constraints: BoxConstraints.loose(_size),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _header(context),
          const Divider(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Spacing.large),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Spacing.large,
                children: [
                  for (final group in helpFor(section)) _group(context, group),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.large,
      vertical: Spacing.medium,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text('Teclas', style: Theme.of(context).textTheme.titleLarge),
        ),
        OutlinedButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );

  Widget _group(BuildContext context, HelpGroup group) => Column(
    key: ValueKey('help-${group.name}'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.small,
    children: [
      Text(
        group.title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      for (final entry in group.keys) _entry(context, entry),
    ],
  );

  Widget _entry(BuildContext context, HelpKey entry) {
    final isApple = switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => true,
      _ => false,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _keysWidth,
          child: Text(
            keysFor(entry.keys, isApple: isApple),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Text(
            entry.action,
            style: TextStyle(color: context.palette.mutedText),
          ),
        ),
      ],
    );
  }
}
