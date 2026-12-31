import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';
import 'package:presenter/features/service_plan/add_announcement.dart';

class AnnouncementForm extends ConsumerStatefulWidget {
  const new({required this.focusNode, super.key});

  final FocusNode focusNode;

  @override
  ConsumerState<AnnouncementForm> createState() => _AnnouncementFormState();
}

class _AnnouncementFormState extends ConsumerState<AnnouncementForm> {
  final _text = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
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
            hintText: 'Escribe el anuncio',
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
  );

  Future<void> _add() async {
    final written = _text.text;
    final result = await addAnnouncement(ref, written);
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
