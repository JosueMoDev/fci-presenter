import 'package:core/core.dart';

String contentCountLabel(ProjectableContent content) {
  final count = content.fragments.length;
  if (ServiceFile.isVideo(content)) return 'Video';
  return ServiceFile.isPdf(content)
      ? '$count ${count == 1 ? 'página' : 'páginas'}'
      : '$count ${count == 1 ? 'imagen' : 'imágenes'}';
}
