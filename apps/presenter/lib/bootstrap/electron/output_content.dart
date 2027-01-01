import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/bootstrap/electron/video_beat_notifier.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/song_backgrounds/shown_background.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/video_beat.dart';

@immutable
class OutputContent {
  const new({
    required this.projection,
    this.background = OutputBackgroundStyle.purple,
    this.imageName,
    this.fadesImage = false,
    this.motion,
    this.theme = const ProjectionTheme(),
    this.textSize = OutputTextSize.normal,
    this.imageShade = ImageShade.full,
    this.video,
    this.animation,
  });

  factory of(ProviderContainer container, String outputId) {
    final settings = container.read(settingsProvider);
    final apart = container.read(apartOutputsProvider)[outputId]?.projection;
    final projection =
        apart ?? container.read<ProjectionState>(projectionProvider);
    final shown = container.read(backgroundOf(projection));
    final beat = container.read(videoBeatProvider);
    return OutputContent(
      projection: projection,
      video: beat?.file == projection.liveFragment?.video ? beat : null,
      animation: apart == null ? container.read(liveAnimationProvider) : null,
      background: container.read(outputBackgroundProvider),
      imageName: shown.imageName,
      fadesImage: shown.fades,
      motion: shown.motion,
      theme: settings.theme,
      textSize: settings.textSizeOf(outputId),
      imageShade: settings.imageShadeOf(outputId),
    );
  }

  factory fromJson(Object? json) => switch (json) {
    {
      'projection': final Map<String, Object?> projection,
      'theme': final Map<String, Object?> theme,
    } =>
      OutputContent(
        projection: ProjectionState.fromJson(projection),
        background:
            OutputBackgroundStyle.values.asNameMap()[json['background']] ??
            OutputBackgroundStyle.purple,
        imageName: switch (json['imageName']) {
          final String name => name,
          _ => null,
        },
        fadesImage: json['fadesImage'] == true,
        motion: MotionBackground.tryFromJson(json['motion']),
        theme: ProjectionTheme.fromJson(theme),
        textSize:
            OutputTextSize.tryFromPercent(json['textSize']) ??
            OutputTextSize.normal,
        imageShade:
            ImageShade.tryFromPercent(json['imageShade']) ?? ImageShade.full,
        video: VideoBeat.tryFromJson(json['video']),
        animation: OccasionAnimation.values.asNameMap()[json['animation']],
      ),
    _ => throw const FormatException('Invalid output content'),
  };

  final ProjectionState projection;
  final OutputBackgroundStyle background;
  final String? imageName;
  final bool fadesImage;
  final MotionBackground? motion;
  final ProjectionTheme theme;
  final OutputTextSize textSize;
  final ImageShade imageShade;
  final VideoBeat? video;
  final OccasionAnimation? animation;

  Map<String, Object?> toJson() => {
    'projection': projection.toJson(),
    'background': background.name,
    'imageName': imageName,
    'fadesImage': fadesImage,
    'motion': ?motion?.toJson(),
    'theme': theme.toJson(),
    'textSize': textSize.percent,
    'imageShade': imageShade.percent,
    'video': ?video?.toJson(),
    'animation': ?animation?.name,
  };
}

void listenOutputContents(ProviderContainer container, VoidCallback onChange) {
  container
    ..listen(apartOutputsProvider, (_, _) => onChange())
    ..listen(liveAnimationProvider, (_, _) => onChange())
    ..listen(videoBeatProvider, (_, _) => onChange())
    ..listen(projectionProvider, (_, _) => onChange())
    ..listen(outputBackgroundProvider, (_, _) => onChange())
    ..listen(backgroundGroupProvider, (_, _) => onChange())
    ..listen(backgroundImageProvider, (_, _) => onChange())
    ..listen(liveSongBackgroundsProvider, (_, _) => onChange())
    ..listen(settingsProvider, (_, _) => onChange());
}
