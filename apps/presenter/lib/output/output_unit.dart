import 'dart:math';
import 'dart:ui';

const double _widestRatio = 16 / 9;

double outputUnitOf(Size screen) =>
    min(screen.width, screen.height * _widestRatio);
