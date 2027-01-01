import 'package:freezed_annotation/freezed_annotation.dart';

part 'asset_location.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class AssetLocation with _$AssetLocation {
  const factory({required String path, String? permission}) = _AssetLocation;

  const new _();

  static AssetLocation? tryFromJson(Object? json) => switch (json) {
    {'path': final String path, 'permission': final String? permission} =>
      AssetLocation(path: path, permission: permission),
    _ => null,
  };

  String get folder {
    final parts = path.split('/').where((part) => part.isNotEmpty).toList();
    final isFolder =
        parts.length > 1 &&
        parts.last == 'assets' &&
        parts[parts.length - 2] == 'fci';
    if (isFolder) return path;
    final base = path.endsWith('/') ? path : '$path/';
    return parts.lastOrNull == 'fci' ? '${base}assets' : '${base}fci/assets';
  }

  Map<String, Object?> toJson() => {'path': path, 'permission': permission};
}
