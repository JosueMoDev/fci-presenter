import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class RelatedSongTile extends StatefulWidget {
  const new({
    required this.related,
    required this.isInService,
    required this.onOpen,
    required this.onAdd,
    super.key,
  });

  final RelatedSong related;
  final bool isInService;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  @override
  State<RelatedSongTile> createState() => _RelatedSongTileState();
}

class _RelatedSongTileState extends State<RelatedSongTile> {
  final _rowFocus = FocusNode();
  final _addFocus = FocusNode();

  String get _shared => [
    ...widget.related.labels,
    if (widget.related.phrase case final phrase?) 'Letra: «$phrase»',
  ].join(' · ');

  @override
  void dispose() {
    _rowFocus.dispose();
    _addFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListTile(
    focusNode: _rowFocus,
    contentPadding: const EdgeInsets.only(left: Spacing.medium, right: 4),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      side: BorderSide(color: context.palette.border),
    ),
    leading: LineIcon(LineIcons.music, color: context.palette.accent),
    title: Text(
      widget.related.song.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    subtitle: Text(_shared, maxLines: 2, overflow: TextOverflow.ellipsis),
    trailing: widget.isInService
        ? _inService(context)
        : IconButton(
            focusNode: _addFocus,
            tooltip: 'Agregar al servicio',
            icon: const LineIcon(LineIcons.add, size: 20),
            onPressed: _add,
          ),
    onTap: widget.onOpen,
  );

  Widget _inService(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: Text(
      'En Mi servicio',
      style: TextStyle(fontSize: 13, color: context.palette.mutedText),
    ),
  );

  void _add() {
    if (_addFocus.hasFocus) _rowFocus.requestFocus();
    widget.onAdd();
  }
}
