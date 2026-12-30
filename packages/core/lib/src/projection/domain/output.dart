import 'package:core/src/projection/domain/output_connection.dart';
import 'package:core/src/projection/domain/output_device.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'output.freezed.dart';

@freezed
abstract class Output with _$Output {
  const factory({
    required String id,
    required String name,
    required int width,
    required int height,
    @Default(false) bool hasOperator,
    String? brand,
    OutputConnection? connection,
    @Default(OutputDevice.monitor) OutputDevice device,
  }) = _Output;
}
