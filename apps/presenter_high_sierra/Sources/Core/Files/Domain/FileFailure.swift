public enum FileFailure: String, Error, CaseIterable {
  case unsupported, unreadable, damaged, needsPassword, notSaved, notConverted
}
