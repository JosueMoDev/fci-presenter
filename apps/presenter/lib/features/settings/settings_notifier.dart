import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<SettingsStore> settingsStoreProvider = Provider(
  (_) => throw UnimplementedError('SettingsStore'),
);

final NotifierProvider<SettingsNotifier, AppSettings> settingsProvider =
    NotifierProvider(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  late Future<void> _ready;

  Future<void> get ready => _ready;

  @override
  AppSettings build() {
    _ready = Future.microtask(_load);
    return const AppSettings();
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(settingsStoreProvider).load();
      if (ref.mounted && state == const AppSettings()) state = saved;
    } on Exception {
      return;
    }
  }

  Future<bool> apply(AppSettings settings) => _change(
    settings.copyWith(
      outputTextSizes: state.outputTextSizes,
      outputImageShades: state.outputImageShades,
      timerMinutes: state.timerMinutes,
      exactTimer: state.exactTimer,
      isAlarmOn: state.isAlarmOn,
      animation: state.animation,
    ),
  );

  Future<bool> resizeText(String outputId, OutputTextSize size) => _change(
    state.copyWith(outputTextSizes: {...state.outputTextSizes, outputId: size}),
  );

  Future<bool> shadeImage(String outputId, ImageShade shade) => _change(
    state.copyWith(
      outputImageShades: {...state.outputImageShades, outputId: shade},
    ),
  );

  Future<bool> chooseTimer(int minutes) =>
      _change(state.copyWith(timerMinutes: minutes, exactTimer: null));

  Future<bool> chooseExactTimer(int seconds) =>
      _change(state.copyWith(exactTimer: seconds));

  Future<bool> toggleAlarm() =>
      _change(state.copyWith(isAlarmOn: !state.isAlarmOn));

  Future<bool> chooseAnimation(OccasionAnimation animation) =>
      _change(state.copyWith(animation: animation));

  Future<bool> _change(AppSettings settings) async {
    state = settings;
    try {
      await ref.read(settingsStoreProvider).save(settings);
      return true;
    } on Exception {
      return false;
    }
  }
}
