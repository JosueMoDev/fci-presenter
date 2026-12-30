import 'package:freezed_annotation/freezed_annotation.dart';

part 'asset_copy.freezed.dart';

@freezed
abstract class AssetCopy with _$AssetCopy {
  const factory({
    required String from,
    required String to,
    required Map<String, String> newNames,
    required List<String> created,
    required List<String> createdFolders,
    required List<String> removableFolders,
    required bool hasSubfolders,
  }) = _AssetCopy;
}
