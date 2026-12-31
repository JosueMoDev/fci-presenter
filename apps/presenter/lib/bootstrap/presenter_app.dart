import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_name.dart';
import 'package:presenter/design_system/app_theme.dart';
import 'package:presenter/design_system/focus_arrows.dart';
import 'package:presenter/design_system/focus_ring.dart';
import 'package:presenter/design_system/single_press.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

class PresenterApp extends ConsumerWidget {
  const new({
    this.home = const ProjectionScreen(),
    this.navigatorKey,
    this.builder,
    super.key,
  });

  static const String title = appName;

  final Widget home;
  final GlobalKey<NavigatorState>? navigatorKey;
  final TransitionBuilder? builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: title,
    navigatorKey: navigatorKey,
    builder: _withFocus,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: switch (ref.watch(
      settingsProvider.select((settings) => settings.appearance),
    )) {
      Appearance.system => ThemeMode.system,
      Appearance.light => ThemeMode.light,
      Appearance.dark => ThemeMode.dark,
    },
    themeAnimationStyle: AnimationStyle.noAnimation,
    home: home,
  );

  Widget _withFocus(BuildContext context, Widget? child) {
    final content = FocusRing(
      child: SinglePress(child: FocusArrows(child: child ?? const SizedBox())),
    );
    return builder?.call(context, content) ?? content;
  }
}
