import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<Alarm?> alarmProvider = Provider((_) => null);

abstract interface class Alarm {
  Future<void> ring();

  Future<void> silence();
}
