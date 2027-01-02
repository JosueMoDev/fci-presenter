public enum SaveFailure: Error, Equatable {
  case missingTitle
  case missingText
  case storage
}
