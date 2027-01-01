import 'package:freezed_annotation/freezed_annotation.dart';

part 'stored_image.freezed.dart';

@freezed
abstract class StoredImage with _$StoredImage {
  const factory({required String name, required String path}) = _StoredImage;
}
