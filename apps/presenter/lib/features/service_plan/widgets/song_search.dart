import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/song_result.dart';
import 'package:presenter/features/songs/song_providers.dart';

class SongSearch extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SongSearch> createState() => _SongSearchState();
}

class _SongSearchState extends ConsumerState<SongSearch> {
  static const double _maxResultsHeight = 280;

  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.small,
    children: [
      TextField(
        key: const ValueKey('song-search'),
        controller: _text,
        focusNode: _focus,
        style: TallControls.fieldStyle,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          fillColor: context.palette.raised,
          prefixIcon: const LineIcon(LineIcons.search, size: 20),
          hintText: 'Nombre, artista o parte de la letra',
        ),
      ),
      if (searchWords(_text.text).isNotEmpty) _results(context),
    ],
  );

  Widget _results(BuildContext context) {
    final matches = ref.watch(songSearchProvider(_text.text)).value;
    if (matches == null) return const SizedBox.shrink();
    final plan = ref.watch(servicePlanProvider).plan;
    final added = {
      for (final item in plan.itemsIn(ServiceSection.music))
        item.content.origin.id,
    };
    final found = [
      for (final match in matches)
        if (!added.contains(match.song.id)) match,
    ];
    if (found.isEmpty) {
      return Text(
        'No hay canciones que coincidan.',
        style: TextStyle(color: context.palette.mutedText),
      );
    }
    return Material(
      color: context.palette.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        side: BorderSide(color: context.palette.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: _maxResultsHeight),
        child: ListView(
          shrinkWrap: true,
          primary: false,
          children: [
            for (final match in found)
              SongResult(
                key: ValueKey('song-result-${match.song.id}'),
                match: match,
                query: _text.text,
                onAdd: () => _add(match.song),
              ),
          ],
        ),
      ),
    );
  }

  void _add(Song song) {
    unawaited(ref.read(servicePlanProvider.notifier).add(song.toProjectable()));
    setState(_text.clear);
    _focus.requestFocus();
  }
}
