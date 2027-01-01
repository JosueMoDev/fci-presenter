import 'package:freezed_annotation/freezed_annotation.dart';

part 'content_origin.freezed.dart';

@freezed
abstract class ContentOrigin with _$ContentOrigin {
  const factory({required String module, required String id}) = _ContentOrigin;
}
