import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';
import 'package:presenter/features/service_plan/add_announcement.dart';
import 'package:presenter/features/service_plan/announcement_kind_style.dart';

class AnnouncementForm extends ConsumerStatefulWidget {
  const new({required this.focusNode, super.key});

  final FocusNode focusNode;

  @override
  ConsumerState<AnnouncementForm> createState() => _AnnouncementFormState();
}

class _AnnouncementFormState extends ConsumerState<AnnouncementForm> {
  final _text = TextEditingController();
  AnnouncementKind _kind = AnnouncementKind.notice;
  String? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Wrap(
        spacing: Spacing.small,
        runSpacing: Spacing.small,
        children: [
          for (final kind in AnnouncementKind.selectable)
            ChoiceButton(
              key: ValueKey('announcement-kind-${kind.name}'),
              label: kind.label,
              height: Spacing.tallControlHeight,
              isSelected: kind == _kind,
              sample: LineIcon(
                kind.icon,
                size: 20,
                color: kind.colorIn(Theme.of(context).brightness),
              ),
              onPressed: () => setState(() => _kind = kind),
            ),
        ],
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Spacing.small,
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('announcement-text'),
              controller: _text,
              focusNode: widget.focusNode,
              style: TallControls.fieldStyle,
              onChanged: (_) => setState(() => _problem = null),
              onSubmitted: (_) => unawaited(_add()),
              decoration: InputDecoration(
                fillColor: context.palette.raised,
                hintText: 'Por ejemplo: ¡Feliz cumpleaños, María!',
                errorText: _problem,
              ),
            ),
          ),
          OutlinedButton(
            key: const ValueKey('add-announcement'),
            onPressed: () => unawaited(_add()),
            child: const Text('Agregar'),
          ),
        ],
      ),
    ],
  );

  Future<void> _add() async {
    final written = _text.text;
    final result = await addAnnouncement(ref, written, _kind);
    if (!mounted) return;
    setState(() {
      switch (result) {
        case AddedAnnouncement.added:
          if (_text.text == written) _text.clear();
          _problem = null;
        case AddedAnnouncement.empty:
          _problem = 'Escribe el anuncio.';
        case AddedAnnouncement.repeated:
          _problem = 'Ese anuncio ya está en la lista.';
        case AddedAnnouncement.failed:
          _problem = 'No se pudo guardar. Intenta de nuevo.';
      }
    });
  }
}
