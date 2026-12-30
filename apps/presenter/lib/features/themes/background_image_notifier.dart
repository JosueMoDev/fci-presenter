import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/themes/image_decoder.dart';

typedef BackgroundImage = ({String name, ui.Image? image, bool isMissing});

final NotifierProvider<BackgroundImageNotifier, BackgroundImage?>
backgroundImageProvider = NotifierProvider(BackgroundImageNotifier.new);

class BackgroundImageNotifier extends Notifier<BackgroundImage?> {
  int _lastRequest = 0;
  ui.Image? _shown;

  @override
  BackgroundImage? build() {
    ref.onDispose(() => _shown?.dispose());
    return null;
  }

  void restore(String name) {
    state = (name: name, image: null, isMissing: false);
    unawaited(retry());
  }

  Future<void> retry() async {
    final name = state?.name;
    if (name == null || state?.image != null) return;
    final request = ++_lastRequest;
    final image = await _load(name);
    if (!_isCurrent(request)) return image?.dispose();
    _show(name, image);
  }

  Future<bool> use(String name) async {
    final request = ++_lastRequest;
    final image = await _load(name);
    if (!_isCurrent(request)) {
      image?.dispose();
      return false;
    }
    if (image == null) return false;
    _show(name, image);
    return true;
  }

  void clear() {
    _lastRequest++;
    _replaceShown(null);
    state = null;
  }

  void rename(Map<String, String> newNames) {
    final current = state;
    final name = newNames[current?.name];
    if (current == null || name == null || name == current.name) return;
    state = (name: name, image: current.image, isMissing: current.isMissing);
  }

  Future<ui.Image?> _load(String name) async {
    await ref.read(assetFolderProvider.notifier).ready;
    if (!ref.mounted) return null;
    final bytes = await ref.read(assetStoreProvider).read(name);
    if (bytes == null || !ref.mounted) return null;
    return await ref.read(decodeImageProvider)(bytes);
  }

  void _show(String name, ui.Image? image) {
    _replaceShown(image);
    state = (name: name, image: image, isMissing: image == null);
  }

  void _replaceShown(ui.Image? image) {
    final previous = _shown;
    _shown = image;
    if (previous == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  bool _isCurrent(int request) => ref.mounted && request == _lastRequest;
}
