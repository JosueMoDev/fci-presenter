import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/occasion_animation.dart';
import 'package:core/src/projection/domain/slide_interval.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'projectable_content.freezed.dart';

@freezed
abstract class ProjectableContent with _$ProjectableContent {
  const factory({
    required ContentOrigin origin,
    required String title,
    required List<Fragment> fragments,
    OccasionAnimation? animation,
    SlideInterval? interval,
  }) = _ProjectableContent;
}
