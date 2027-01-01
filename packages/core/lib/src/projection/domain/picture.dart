import 'package:freezed_annotation/freezed_annotation.dart';

part 'picture.freezed.dart';

@freezed
abstract class Picture with _$Picture {
  const factory({required String file, int? page}) = _Picture;
}
