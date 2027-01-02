public func areSimilarWords(_ one: String, _ other: String) -> Bool {
  let first = Array(one.utf16)
  let second = Array(other.utf16)
  let difference = first.count - second.count
  if abs(difference) > 1 { return false }
  let shortest = difference < 0 ? first.count : second.count
  var start = 0
  while start < shortest && first[start] == second[start] {
    start += 1
  }
  if start == shortest { return true }
  if difference > 0 { return endEqually(first, start + 1, second, start) }
  if difference < 0 { return endEqually(first, start, second, start + 1) }
  return endEqually(first, start + 1, second, start + 1)
    || (start + 1 < shortest && first[start] == second[start + 1]
      && first[start + 1] == second[start] && endEqually(first, start + 2, second, start + 2))
}

private func endEqually(_ one: [UInt16], _ start: Int, _ other: [UInt16], _ otherStart: Int) -> Bool {
  var index = 0
  while start + index < one.count {
    if one[start + index] != other[otherStart + index] { return false }
    index += 1
  }
  return true
}
