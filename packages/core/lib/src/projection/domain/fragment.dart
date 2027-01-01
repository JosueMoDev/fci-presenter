import 'package:core/src/projection/domain/card_design.dart';
import 'package:core/src/projection/domain/fragment_layout.dart';
import 'package:core/src/projection/domain/picture.dart';
import 'package:core/src/projection/domain/points_slide.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'fragment.freezed.dart';

@freezed
abstract class Fragment with _$Fragment {
  const factory({
    required String id,
    required String text,
    String? citation,
    String? attribution,
    @Default(FragmentLayout.full) FragmentLayout layout,
    Picture? picture,
    String? video,
    @Default(<String>[]) List<String> names,
    @Default(CardDesign.classic) CardDesign design,
    PointsSlide? points,
  }) = _Fragment;
}
