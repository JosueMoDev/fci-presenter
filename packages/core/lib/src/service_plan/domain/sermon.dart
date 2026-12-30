import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/fragment_layout.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sermon.freezed.dart';

@freezed
abstract class Sermon with _$Sermon {
  const factory({@Default('') String topic, @Default('') String preacher}) =
      _Sermon;

  const new _();

  bool get isEmpty => topic.trim().isEmpty && preacher.trim().isEmpty;

  bool get isComplete => topic.trim().isNotEmpty && preacher.trim().isNotEmpty;

  ProjectableContent toProjectable() => ProjectableContent(
    origin: const ContentOrigin(module: 'service', id: 'sermon'),
    title: 'Tarjeta de la predicación',
    fragments: [
      Fragment(
        id: 'card',
        text: topic.trim(),
        attribution: preacher.trim(),
        layout: FragmentLayout.lowerCard,
      ),
    ],
  );
}
