import 'dart:async';
import 'dart:ui' as ui;

import 'package:core/core.dart';

typedef LoadPicture = Future<ui.Image?> Function(Picture picture);
typedef _Request = ({List<bool Function()> waiters, Future<bool> isDone});

class PictureCache {
  new({required this._load, this._capacity = 6});

  final LoadPicture _load;
  final int _capacity;
  final _images = <Picture, ui.Image>{};
  final _requests = <Picture, _Request>{};
  Future<void> _last = Future.value();
  bool _isDisposed = false;

  ui.Image? take(Picture picture) {
    final image = _images.remove(picture);
    if (image == null) return null;
    _images[picture] = image;
    return image.clone();
  }

  Future<ui.Image?> load(
    Picture picture, {
    required bool Function() isWanted,
  }) async {
    final ready = take(picture);
    if (ready != null) return ready;
    final request = _requests[picture] ??= _request(picture);
    request.waiters.add(isWanted);
    final isDone = await request.isDone;
    if (!isWanted()) return null;
    return isDone ? take(picture) : await load(picture, isWanted: isWanted);
  }

  Future<void> prepare(
    Picture picture, {
    required bool Function() isWanted,
  }) async => (await load(picture, isWanted: isWanted))?.dispose();

  void dispose() {
    _isDisposed = true;
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  _Request _request(Picture picture) {
    final waiters = <bool Function()>[];
    final isDone = _last.then((_) => _fetch(picture, waiters));
    _last = isDone;
    return (waiters: waiters, isDone: isDone);
  }

  Future<bool> _fetch(Picture picture, List<bool Function()> waiters) async {
    if (!_isDisposed && !waiters.any((isWanted) => isWanted())) {
      _requests.remove(picture);
      return false;
    }
    final image = _isDisposed ? null : await _loadSafely(picture);
    _requests.remove(picture);
    if (image != null) _keep(picture, image);
    return true;
  }

  Future<ui.Image?> _loadSafely(Picture picture) async {
    try {
      return await _load(picture);
    } on Object {
      return null;
    }
  }

  void _keep(Picture picture, ui.Image image) {
    if (_isDisposed) return image.dispose();
    _images[picture] = image;
    if (_images.length > _capacity) {
      _images.remove(_images.keys.first)?.dispose();
    }
  }
}
