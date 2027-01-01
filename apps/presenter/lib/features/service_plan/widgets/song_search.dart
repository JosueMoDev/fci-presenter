import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/marking/markable_list.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/song_result.dart';
import 'package:presenter/features/songs/song_providers.dart';

class SongSearch extends ConsumerStatefulWidget {
  const new({required this.focusNode, super.key});

  final FocusNode focusNode;

  @override
  ConsumerState<SongSearch> createState() => _SongSearchState();
}

class _SongSearchState extends ConsumerState<SongSearch> {
  static const double _maxResultsHeight = 280;

  final _text = TextEditingController();
  List<SongMatch>? _latest;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final found = _found();
    return MarkableList(
      items: [
        for (final match in found ?? const <SongMatch>[])
          Markable(id: _idOf(match), onOpen: () => _add(match.song)),
      ],
      query: _text.text,
      searchFocus: widget.focusNode,
      builder: (scroll, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.small,
        children: [
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _leave,
            },
            child: TextField(
              key: const ValueKey('song-search'),
              controller: _text,
              focusNode: widget.focusNode,
              style: TallControls.fieldStyle,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                fillColor: context.palette.raised,
                prefixIcon: const LineIcon(LineIcons.search, size: 20),
                hintText: 'Nombre, artista o parte de la letra',
              ),
            ),
          ),
          if (found != null)
            _results(context, found, scroll)
          else if (searchWords(_text.text).isNotEmpty)
            _message(context, _waiting),
        ],
      ),
    );
  }

  String get _waiting => ref.watch(songSearchProvider(_text.text)).hasError
      ? 'No se pudo buscar. Intenta de nuevo.'
      : 'Buscando…';

  List<SongMatch>? _matches(AsyncValue<List<SongMatch>> current) {
    if (current.hasError) return _latest = null;
    return _latest = current.value ?? _latest;
  }

  Object _idOf(SongMatch match) => ('song-result', match.song.id);

  List<SongMatch>? _found() {
    if (searchWords(_text.text).isEmpty) {
      _latest = null;
      return null;
    }
    final matches = _matches(ref.watch(songSearchProvider(_text.text)));
    if (matches == null) return null;
    final plan = ref.watch(servicePlanProvider).plan;
    final added = {
      for (final item in plan.itemsIn(ServiceSection.music))
        item.content.origin.id,
    };
    return [
      for (final match in matches)
        if (!added.contains(match.song.id)) match,
    ];
  }

  Widget _results(
    BuildContext context,
    List<SongMatch> found,
    ScrollController scroll,
  ) {
    if (found.isEmpty) {
      return _message(
        context,
        _latest?.isEmpty ?? true
            ? 'No hay canciones que coincidan.'
            : 'Ya está en este servicio.',
      );
    }
    final list = Material(
      color: context.palette.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        side: BorderSide(color: context.palette.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: _maxResultsHeight),
        child: ListView.builder(
          shrinkWrap: true,
          controller: scroll,
          itemCount: found.length,
          itemBuilder: (_, index) => _row(found[index]),
        ),
      ),
    );
    if (!found.first.isSimilar) return list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.small,
      children: [_message(context, 'Parecidas'), list],
    );
  }

  Widget _message(BuildContext context, String text) =>
      Text(text, style: TextStyle(color: context.palette.mutedText));

  Widget _row(SongMatch match) => MarkFrame(
    key: ValueKey('mark-${match.song.id}'),
    id: _idOf(match),
    child: SongResult(
      key: ValueKey('song-result-${match.song.id}'),
      match: match,
      query: _text.text,
      onAdd: () => _add(match.song),
    ),
  );

  void _add(Song song) {
    unawaited(ref.read(servicePlanProvider.notifier).add(song.toProjectable()));
    setState(_text.clear);
    widget.focusNode.requestFocus();
  }

  void _leave() {
    setState(_text.clear);
    widget.focusNode.unfocus();
  }
}
