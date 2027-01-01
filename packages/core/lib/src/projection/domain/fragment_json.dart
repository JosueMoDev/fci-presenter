import 'package:core/src/projection/domain/card_design.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/fragment_layout.dart';
import 'package:core/src/projection/domain/picture.dart';
import 'package:core/src/projection/domain/points_slide.dart';

Map<String, Object?> fragmentToJson(Fragment fragment) => {
  'id': fragment.id,
  'text': fragment.text,
  'citation': fragment.citation,
  'attribution': fragment.attribution,
  'layout': fragment.layout.name,
  if (fragment.picture case final picture?)
    'picture': {'file': picture.file, 'page': picture.page},
  'video': ?fragment.video,
  if (fragment.names.isNotEmpty) 'names': fragment.names,
  if (fragment.design != CardDesign.classic) 'design': fragment.design.name,
  'points': ?fragment.points?.toJson(),
};

Fragment fragmentFromJson(Object? json) => switch (json) {
  {
    'id': final String id,
    'text': final String text,
    'citation': final String? citation,
    'attribution': final String? attribution,
  } =>
    Fragment(
      id: id,
      text: text,
      citation: citation,
      attribution: attribution,
      layout:
          FragmentLayout.values.asNameMap()[json['layout']] ??
          FragmentLayout.full,
      picture: _pictureFromJson(json['picture']),
      video: switch (json['video']) {
        final String file => file,
        _ => null,
      },
      names: switch (json['names']) {
        final List<Object?> names => names.whereType<String>().toList(),
        _ => const [],
      },
      design:
          CardDesign.values.asNameMap()[json['design']] ?? CardDesign.classic,
      points: PointsSlide.tryFromJson(json['points']),
    ),
  _ => throw const FormatException('Invalid fragment'),
};

Picture? _pictureFromJson(Object? json) => switch (json) {
  {'file': final String file, 'page': final int? page} => Picture(
    file: file,
    page: page,
  ),
  _ => null,
};
