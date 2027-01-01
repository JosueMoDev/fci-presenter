import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

ImageProvider imageSourceOf(StoredImage image) => NetworkImage(
  Uri.base.resolve('/__images/${Uri.encodeComponent(image.name)}').toString(),
);
