import 'package:core/src/projection/domain/occasion_animation.dart';

enum AnnouncementKind {
  offering(isFixed: true),
  notice,
  birthday(animation: OccasionAnimation.confetti),
  christmas(animation: OccasionAnimation.snow);

  new({this.animation, this.isFixed = false});

  final OccasionAnimation? animation;
  final bool isFixed;

  static List<AnnouncementKind> get selectable => [
    for (final kind in values)
      if (!kind.isFixed) kind,
  ];
}
