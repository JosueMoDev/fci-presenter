import 'package:freezed_annotation/freezed_annotation.dart';

part 'fragment.freezed.dart';

@freezed
abstract class Fragment with _$Fragment {
  const factory({
    required String id,
    required String text,
    String? citation,
    String? attribution,
  }) = _Fragment;
}
