import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/slide_interval.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'projectable_content.freezed.dart';

@freezed
abstract class ProjectableContent with _$ProjectableContent {
  const factory({
    required ContentOrigin origin,
    required String title,
    required List<Fragment> fragments,
    SlideInterval? interval,
  }) = _ProjectableContent;

  const new _();

  bool get passesAlone => interval != null && fragments.length > 1;

  ProjectableContent keeping(Fragment shown) => copyWith(
    fragments: [
      for (final fragment in fragments)
        if (fragment.id == shown.id) shown else fragment,
    ],
  );
}
