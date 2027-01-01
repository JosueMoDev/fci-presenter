import 'package:core/core.dart';
import 'package:flutter/services.dart';

class NativeLocationAccess implements LocationAccess {
  const new();

  static const defaultLocation = 'dev';
  static const _channel = MethodChannel('display/folders');

  @override
  Future<AssetLocation?> choose() async {
    try {
      final chosen = await _channel.invokeMapMethod<String, Object?>('choose');
      return AssetLocation.tryFromJson(chosen);
    } on Exception {
      return null;
    }
  }

  @override
  Future<AssetLocation?> open(AssetLocation? location) async {
    try {
      if (location == null) {
        final home = await _channel.invokeMethod<String>('home');
        return home == null
            ? null
            : AssetLocation(path: '$home/$defaultLocation');
      }
      final permission = location.permission;
      if (permission == null) return location;
      final path = await _channel.invokeMethod<String>('open', permission);
      return path == null ? null : location.copyWith(path: path);
    } on Exception {
      return null;
    }
  }

  @override
  Future<bool> reveal(String path) async {
    try {
      return await _channel.invokeMethod<bool>('reveal', path) ?? false;
    } on Exception {
      return false;
    }
  }
}
