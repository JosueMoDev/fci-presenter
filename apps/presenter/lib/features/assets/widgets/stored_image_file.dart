import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

ImageProvider imageSourceOf(StoredImage image) => FileImage(File(image.path));
