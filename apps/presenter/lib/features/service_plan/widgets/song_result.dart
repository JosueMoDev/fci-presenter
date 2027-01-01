import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class SongResult extends StatelessWidget {
  const new({
    required this.match,
    required this.query,
    required this.onAdd,
    super.key,
  });

  final SongMatch match;
  final String query;
  final VoidCallback onAdd;

  String get _details {
    final phrase = _phrase;
    return [
      if (match.song.artists.isNotEmpty) match.song.artists.join(', '),
      if (phrase != null) 'En la letra: “…$phrase…”',
    ].join(' · ');
  }

  String? get _phrase {
    final index = match.lineIndex;
    if (index == null) return null;
    final phrases = projectableLines(match.song.lyrics)[index].split('\n');
    final words = searchWords(query);
    return phrases.firstWhere(
      (phrase) => matchesWords(phrase, words),
      orElse: () => phrases.join(' / '),
    );
  }

  @override
  Widget build(BuildContext context) => InkWell(
    canRequestFocus: false,
    onTap: onAdd,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
      child: Row(
        spacing: Spacing.medium,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  match.song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                if (_details.isNotEmpty)
                  Text(
                    _details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.palette.mutedText,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            'Agregar',
            style: TextStyle(
              color: context.palette.accent,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
