import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

List<SingleActivator> commandActivators(LogicalKeyboardKey key) => [
  SingleActivator(key, meta: true, includeRepeats: false),
  SingleActivator(key, control: true, includeRepeats: false),
];
