import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

final NotifierProvider<AnimationNotifier, bool> animationSwitchProvider =
    NotifierProvider(AnimationNotifier.new);

final Provider<OccasionAnimation?> liveAnimationProvider = Provider(
  (ref) => ref.watch(animationSwitchProvider)
      ? ref.watch(settingsProvider.select((settings) => settings.animation))
      : null,
);

final Provider<bool> movesPreviewsProvider = Provider((_) => true);

OccasionAnimation? watchAnimation(WidgetRef ref, String outputId) =>
    ref.watch(
      apartOutputsProvider.select((apart) => apart.containsKey(outputId)),
    )
    ? null
    : ref.watch(liveAnimationProvider);

class AnimationNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void turnOff() => state = false;

  Future<void> show(OccasionAnimation animation) async {
    state = true;
    await ref.read(settingsProvider.notifier).chooseAnimation(animation);
  }
}
