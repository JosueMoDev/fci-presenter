import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';

@immutable
class OutputContent {
  const new({
    required this.projection,
    this.background = OutputBackgroundStyle.purple,
    this.imageName,
    this.theme = const ProjectionTheme(),
    this.textSize = OutputTextSize.normal,
    this.imageShade = ImageShade.full,
  });

  factory of(ProviderContainer container, String outputId) {
    final settings = container.read(settingsProvider);
    final image = container.read(backgroundImageProvider);
    return OutputContent(
      projection:
          container.read(apartOutputsProvider)[outputId]?.projection ??
          container.read(projectionProvider),
      background: container.read(outputBackgroundProvider),
      imageName: image?.image == null ? null : image?.name,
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
        theme: ProjectionTheme.fromJson(theme),
        textSize:
            OutputTextSize.tryFromPercent(json['textSize']) ??
            OutputTextSize.normal,
        imageShade:
            ImageShade.tryFromPercent(json['imageShade']) ?? ImageShade.full,
      ),
    _ => throw const FormatException('Invalid output content'),
  };

  final ProjectionState projection;
  final OutputBackgroundStyle background;
  final String? imageName;
  final ProjectionTheme theme;
  final OutputTextSize textSize;
  final ImageShade imageShade;

  Map<String, Object?> toJson() => {
    'projection': projection.toJson(),
    'background': background.name,
    'imageName': imageName,
    'theme': theme.toJson(),
    'textSize': textSize.percent,
    'imageShade': imageShade.percent,
  };
}

void listenOutputContents(ProviderContainer container, VoidCallback onChange) {
  container
    ..listen(apartOutputsProvider, (_, _) => onChange())
    ..listen(projectionProvider, (_, _) => onChange())
    ..listen(outputBackgroundProvider, (_, _) => onChange())
    ..listen(backgroundImageProvider, (_, _) => onChange())
    ..listen(settingsProvider, (_, _) => onChange());
}
