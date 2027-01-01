import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/picture.dart';
import 'package:core/src/projection/domain/projectable_content.dart';

abstract final class ServiceFile {
  static const module = 'files';

  static ProjectableContent pdf({
    required String id,
    required String name,
    required String file,
    required int pageCount,
  }) => ProjectableContent(
    origin: ContentOrigin(module: module, id: id),
    title: name,
    fragments: [
      for (var page = 1; page <= pageCount; page++)
        Fragment(
          id: 'page-$page',
          text: 'Página $page',
          picture: Picture(file: file, page: page),
        ),
    ],
  );

  static ProjectableContent images({
    required String id,
    required List<({String name, String file})> images,
  }) {
    final fragments = [
      for (final (:name, :file) in images)
        Fragment(
          id: file,
          text: name,
          picture: Picture(file: file),
        ),
    ];
    return ProjectableContent(
      origin: ContentOrigin(module: module, id: id),
      title: _titleOf(fragments),
      fragments: fragments,
    );
  }

  static ProjectableContent video({
    required String id,
    required String name,
    required String file,
  }) => ProjectableContent(
    origin: ContentOrigin(module: module, id: id),
    title: name,
    fragments: [Fragment(id: file, text: name, video: file)],
  );

  static bool isVideo(ProjectableContent content) =>
      content.fragments.firstOrNull?.video != null;

  static bool isGroup(ProjectableContent content) =>
      content.origin.module == module &&
      !isPdf(content) &&
      content.fragments.length > 1;

  static bool isPdf(ProjectableContent content) =>
      content.fragments.firstOrNull?.picture?.page != null;

  static Set<String> namesIn(Iterable<ProjectableContent> contents) => {
    for (final content in contents)
      for (final fragment in content.fragments) ...[
        ?fragment.picture?.file,
        ?fragment.video,
      ],
  };

  static ProjectableContent moveImage(
    ProjectableContent group,
    int from,
    int to,
  ) {
    if (to < 0 || to >= group.fragments.length) return group;
    final fragments = [...group.fragments];
    final moved = fragments.removeAt(from);
    return _withImages(group, fragments..insert(to, moved));
  }

  static ProjectableContent withoutImage(ProjectableContent group, int index) =>
      group.fragments.length == 1
      ? group
      : _withImages(group, [...group.fragments]..removeAt(index));

  static ProjectableContent _withImages(
    ProjectableContent group,
    List<Fragment> images,
  ) => group.copyWith(title: _titleOf(images), fragments: images);

  static String _titleOf(List<Fragment> images) => images.length == 1
      ? images.first.text
      : '${images.first.text} y ${images.length - 1} más';
}
