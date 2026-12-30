import 'package:freezed_annotation/freezed_annotation.dart';

part 'asset_folder_status.freezed.dart';

@freezed
abstract class AssetFolderStatus with _$AssetFolderStatus {
  const factory({
    required String path,
    int? imageCount,
    @Default(0) int fileCount,
  }) = _AssetFolderStatus;

  const new _();

  bool get isAvailable => imageCount != null;
}
