import 'package:core/src/projection/domain/output.dart';

abstract interface class DisplayGateway {
  Stream<List<Output>> get outputs;

  Future<bool> open(String outputId);

  Future<bool> close(String outputId);
}
