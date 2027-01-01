bool areSimilarWords(String one, String other) {
  final difference = one.length - other.length;
  if (difference.abs() > 1) return false;
  final shortest = difference < 0 ? one.length : other.length;
  var start = 0;
  while (start < shortest && one.codeUnitAt(start) == other.codeUnitAt(start)) {
    start++;
  }
  if (start == shortest) return true;
  if (difference > 0) return _endEqually(one, start + 1, other, start);
  if (difference < 0) return _endEqually(one, start, other, start + 1);
  return _endEqually(one, start + 1, other, start + 1) ||
      (start + 1 < shortest &&
          one.codeUnitAt(start) == other.codeUnitAt(start + 1) &&
          one.codeUnitAt(start + 1) == other.codeUnitAt(start) &&
          _endEqually(one, start + 2, other, start + 2));
}

bool _endEqually(String one, int start, String other, int otherStart) {
  for (var index = 0; start + index < one.length; index++) {
    if (one.codeUnitAt(start + index) != other.codeUnitAt(otherStart + index)) {
      return false;
    }
  }
  return true;
}
