import 'package:core/src/bible/domain/verse_id.dart';
import 'package:core/src/projection/domain/projectable_content.dart';

final _verses = RegExp(r':[\d,-]+(?= · )');

ProjectableContent? joinReferences(
  ProjectableContent reference,
  ProjectableContent other,
) {
  if (reference.origin.module != other.origin.module) return null;
  final id = VerseId.tryParse(reference.origin.id);
  final otherId = VerseId.tryParse(other.origin.id);
  if (id == null || otherId == null) return null;
  final joined = id.joinedWith(otherId);
  if (joined == null) return null;
  return reference.copyWith(
    origin: reference.origin.copyWith(id: '$joined'),
    title: reference.title.replaceFirst(_verses, ':${joined.label}'),
  );
}
