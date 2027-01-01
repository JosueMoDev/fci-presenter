import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';

const _weekdays = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];
const _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

final Provider<String> serviceTitleProvider = Provider((ref) {
  final day = ref.watch(clockProvider)();
  final weekday = _weekdays[day.weekday - 1];
  return 'Servicio del $weekday ${day.day} de ${_months[day.month - 1]}';
});
