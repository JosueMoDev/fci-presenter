import 'package:core/core.dart';
import 'package:presenter/output/animations/animation_scene.dart';
import 'package:presenter/output/animations/applause_scene.dart';
import 'package:presenter/output/animations/balloons_scene.dart';
import 'package:presenter/output/animations/blue_and_white_scene.dart';
import 'package:presenter/output/animations/confetti_scene.dart';
import 'package:presenter/output/animations/fireworks_scene.dart';
import 'package:presenter/output/animations/flowers_scene.dart';
import 'package:presenter/output/animations/hearts_scene.dart';
import 'package:presenter/output/animations/snow_scene.dart';
import 'package:presenter/output/animations/soft_lights_scene.dart';
import 'package:presenter/output/animations/stars_scene.dart';
import 'package:presenter/output/animations/ties_scene.dart';

extension AnimationStyle on OccasionAnimation {
  String get label => switch (this) {
    OccasionAnimation.confetti => 'Confeti',
    OccasionAnimation.snow => 'Nieve',
    OccasionAnimation.hearts => 'Corazones',
    OccasionAnimation.flowers => 'Flores',
    OccasionAnimation.ties => 'Corbatas',
    OccasionAnimation.applause => 'Aplausos',
    OccasionAnimation.balloons => 'Globos',
    OccasionAnimation.fireworks => 'Fuegos artificiales',
    OccasionAnimation.stars => 'Estrellas',
    OccasionAnimation.softLights => 'Luces suaves',
    OccasionAnimation.blueAndWhite => 'Azul y blanco',
  };

  String get occasion => switch (this) {
    OccasionAnimation.confetti => 'Cumpleaños',
    OccasionAnimation.snow => 'Navidad',
    OccasionAnimation.hearts => 'San Valentín',
    OccasionAnimation.flowers => 'Día de la Madre',
    OccasionAnimation.ties => 'Día del Padre',
    OccasionAnimation.applause => 'Reconocimientos',
    OccasionAnimation.balloons => 'Aniversarios',
    OccasionAnimation.fireworks => 'Año Nuevo',
    OccasionAnimation.stars => 'Niños y jóvenes',
    OccasionAnimation.softLights => 'Alabanza',
    OccasionAnimation.blueAndWhite => 'Independencia',
  };

  AnimationScene createScene() => switch (this) {
    OccasionAnimation.confetti => ConfettiScene(),
    OccasionAnimation.snow => SnowScene(),
    OccasionAnimation.hearts => HeartsScene(),
    OccasionAnimation.flowers => FlowersScene(),
    OccasionAnimation.ties => TiesScene(),
    OccasionAnimation.applause => ApplauseScene(),
    OccasionAnimation.balloons => BalloonsScene(),
    OccasionAnimation.fireworks => FireworksScene(),
    OccasionAnimation.stars => StarsScene(),
    OccasionAnimation.softLights => SoftLightsScene(),
    OccasionAnimation.blueAndWhite => BlueAndWhiteScene(),
  };
}
