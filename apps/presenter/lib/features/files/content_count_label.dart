import 'package:core/core.dart';
import 'package:presenter/design_system/line_count_label.dart';

String contentCountLabel(ProjectableContent content) {
  final count = content.fragments.length;
  if (content.origin.module != ServiceFile.module) return lineCountLabel(count);
  if (ServiceFile.isVideo(content)) return 'Video';
  return ServiceFile.isPdf(content)
      ? '$count ${count == 1 ? 'página' : 'páginas'}'
      : '$count ${count == 1 ? 'imagen' : 'imágenes'}';
}
