public protocol BibleProvider: AnyObject {
  func versions() -> Deferred<Result<[BibleVersion], BibleFailure>>

  func books(_ version: BibleVersion) -> Deferred<Result<[BibleBook], BibleFailure>>

  func chapter(_ version: BibleVersion, _ book: BibleBook, _ number: Int)
    -> Deferred<Result<BibleChapter, BibleFailure>>

  func search(_ version: BibleVersion, _ query: String) -> Deferred<Result<BibleMatches, BibleFailure>>
}
