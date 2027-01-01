import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/files/group_actions.dart';
import 'package:presenter/features/files/widgets/interval_picker.dart';
import 'package:presenter/features/files/widgets/picture_tile.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

class PictureGrid extends ConsumerWidget {
  const new({required this.content, super.key});

  static const double _maxTileWidth = 240;
  static const double _labelHeight = 44;
  static const double _actionsHeight = 44;
  static const double _aspectRatio = 16 / 9;

  final ProjectableContent content;

  bool get _isGroup => ServiceFile.isGroup(content);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(
      projectionProvider.select(
        (state) => state.liveContent?.origin == content.origin
            ? state.liveFragment?.id
            : null,
      ),
    );
    final tiles = _tiles(live);
    if (!_isGroup) return tiles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.medium,
            Spacing.medium,
            Spacing.medium,
            0,
          ),
          child: IntervalPicker(group: content),
        ),
        Expanded(child: tiles),
      ],
    );
  }

  Widget _tiles(String? live) => Consumer(
    builder: (_, ref, _) => LayoutBuilder(
      builder: (_, constraints) {
        final width = constraints.maxWidth - Spacing.medium;
        final columns = (width / (_maxTileWidth + Spacing.medium)).ceil();
        final tileWidth = width / columns - Spacing.medium;
        return GridView.builder(
          primary: false,
          padding: const EdgeInsets.all(Spacing.medium),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: Spacing.medium,
            crossAxisSpacing: Spacing.medium,
            mainAxisExtent:
                tileWidth / _aspectRatio +
                _labelHeight +
                (_isGroup ? _actionsHeight : 0),
          ),
          itemCount: content.fragments.length,
          itemBuilder: (_, index) => _tile(ref, index, live),
        );
      },
    ),
  );

  Widget _tile(WidgetRef ref, int index, String? live) {
    final fragment = content.fragments[index];
    final isLive = fragment.id == live;
    return PictureTile(
      key: ValueKey('picture-${index + 1}'),
      number: index + 1,
      fragment: fragment,
      isLive: isLive,
      onProject: () =>
          ref.read(projectionProvider.notifier).project(content, fragment),
      actions: _isGroup
          ? PictureActions(
              onMoveBefore: index == 0 ? null : () => _move(ref, index, -1),
              onMoveAfter: index == content.fragments.length - 1
                  ? null
                  : () => _move(ref, index, 1),
              onRemove: isLive
                  ? null
                  : () => updateGroup(
                      ref,
                      ServiceFile.withoutImage(content, index),
                    ),
            )
          : null,
    );
  }

  void _move(WidgetRef ref, int index, int step) =>
      updateGroup(ref, ServiceFile.moveImage(content, index, index + step));
}
