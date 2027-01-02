private let versesInTitle = TextPattern(#":[\d,-]+(?= · )"#)

public func joinReferences(_ reference: ProjectableContent, _ other: ProjectableContent) -> ProjectableContent? {
  guard reference.origin.module == other.origin.module,
    let id = VerseId.tryParse(reference.origin.id),
    let otherId = VerseId.tryParse(other.origin.id),
    let joined = id.joinedWith(otherId)
  else { return nil }
  return reference.with(
    origin: reference.origin.with(id: joined.description),
    title: versesInTitle.replacingFirst(in: reference.title, with: ":\(joined.label)"))
}
