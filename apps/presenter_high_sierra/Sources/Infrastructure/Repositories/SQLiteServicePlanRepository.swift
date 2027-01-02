import Core

public final class SQLiteServicePlanRepository: ServicePlanRepository {
  private static let automaticPace = "automatic"
  private static let manualPace = "manual"
  private static let allTables: Set<LibraryTable> = [.serviceItems, .announcements, .sermons, .visitors, .session]

  private let database: LibraryDatabase

  public init(_ database: LibraryDatabase) {
    self.database = database
  }

  public func load() -> Deferred<ServicePlan> {
    database.read { connection in
      let plan = Plan(connection)
      let finishedItems = try plan.items(isFinished: true)
      let canRecover =
        try !finishedItems.isEmpty || !plan.announcements(isFinished: true).isEmpty
        || plan.sermon(isFinished: true) != nil || !plan.visitors(isFinished: true).isEmpty
      return ServicePlan(
        items: try plan.contentsOf(try plan.items(isFinished: false)),
        welcome: try plan.text(LibrarySchema.welcomeRowId) ?? defaultWelcome,
        sermon: try plan.sermon(isFinished: false) ?? Sermon(),
        visitors: Visitors(
          message: try plan.text(LibrarySchema.visitorsMessageRowId) ?? Visitors.defaultMessage,
          names: try plan.visitors(isFinished: false),
          passesAlone: try plan.text(LibrarySchema.visitorsPaceRowId) != SQLiteServicePlanRepository.manualPace),
        canRecover: canRecover)
    }
  }

  public func finishedItems() -> Deferred<[ServiceItem]> {
    database.read { connection in
      let plan = Plan(connection)
      return try plan.contentsOf(try plan.items(isFinished: true))
    }
  }

  public func saveItems(_ items: [ServiceItem]) -> Deferred<Void> {
    database.write([.serviceItems]) { connection in
      let plan = Plan(connection)
      try plan.deleteItems(isFinished: false)
      try plan.insert(
        items.map { item in
          [
            "module": .text(item.content.origin.module), "content_id": .text(item.content.origin.id),
            "section": .text(item.section.rawValue), "title": SQLValue(Plan.storedTitle(item.content)),
            "fragments": SQLValue(Plan.storedFragments(item.content)), "interval": SQLValue(item.content.interval?.seconds),
          ]
        })
    }
  }

  public func saveWelcome(_ text: String) -> Deferred<Void> {
    database.write([.session]) { try Plan($0).saveText(LibrarySchema.welcomeRowId, text) }
  }

  public func saveVisitors(_ visitors: Visitors) -> Deferred<Void> {
    database.write([.session, .visitors]) { connection in
      let plan = Plan(connection)
      try plan.saveText(LibrarySchema.visitorsMessageRowId, visitors.message)
      try plan.saveText(
        LibrarySchema.visitorsPaceRowId,
        visitors.passesAlone ? SQLiteServicePlanRepository.automaticPace : SQLiteServicePlanRepository.manualPace)
      try plan.saveNames(visitors.names, isFinished: false)
    }
  }

  public func saveSermon(_ sermon: Sermon) -> Deferred<Void> {
    database.write([.sermons]) { connection in
      let plan = Plan(connection)
      if sermon == Sermon() { return try plan.deleteSermon(isFinished: false) }
      try connection.upsert(
        .sermons, keys: ["is_finished": SQLValue(false)],
        values: [
          "topic": .text(sermon.topic), "preacher": .text(sermon.preacher), "title": SQLValue(sermon.title?.rawValue),
          "design": .text(sermon.design.rawValue), "points_mode": .text(sermon.pointsMode.rawValue),
          "points": .text(JSON.array(sermon.points.map { $0.toJson() }).text),
        ])
    }
  }

  public func finish() -> Deferred<Void> {
    database.write(SQLiteServicePlanRepository.allTables) { connection in
      let plan = Plan(connection)
      let items = try plan.items(isFinished: false)
      let announcements = try plan.announcements(isFinished: false)
      let sermon = try plan.sermon(isFinished: false)
      let visitors = try plan.visitors(isFinished: false)
      if items.isEmpty && announcements.isEmpty && (sermon?.isEmpty ?? true) && visitors.isEmpty { return }
      try plan.deleteItems(isFinished: true)
      try connection.execute("DELETE FROM announcement_rows WHERE is_finished = 1")
      try connection.execute("UPDATE service_item_rows SET is_finished = 1")
      try connection.execute("UPDATE announcement_rows SET is_finished = 1")
      try plan.saveNames(visitors, isFinished: true)
      try plan.saveNames([], isFinished: false)
      try plan.deleteSermon(isFinished: true)
      try connection.execute("UPDATE sermon_rows SET is_finished = 1")
    }
  }

  public func recover() -> Deferred<Void> {
    database.write(SQLiteServicePlanRepository.allTables) { connection in
      let plan = Plan(connection)
      let finished = try plan.items(isFinished: true)
      let current = try plan.items(isFinished: false)
      let hasReading = finished.contains(where: Plan.isReading)
      try connection.execute("DELETE FROM service_item_rows")
      try plan.insert(
        (finished + current.filter { !hasReading || !Plan.isReading($0) }).map(Plan.copyOf))
      try connection.execute("UPDATE announcement_rows SET is_finished = 0")
      let names = Visitors(names: try plan.visitors(isFinished: true))
        .withNamesFrom(try plan.visitors(isFinished: false).joined(separator: "\n")).names
      try plan.saveNames(names, isFinished: false)
      try plan.saveNames([], isFinished: true)
      if try plan.sermon(isFinished: true) == nil { return }
      try plan.deleteSermon(isFinished: false)
      try connection.execute("UPDATE sermon_rows SET is_finished = 0")
    }
  }
}

private struct Plan {
  let connection: SQLiteConnection

  init(_ connection: SQLiteConnection) {
    self.connection = connection
  }

  func text(_ rowId: Int) throws -> String? {
    try connection.query("SELECT data FROM session_rows WHERE id = ?", [.int(Int64(rowId))]).first?["data"].text
  }

  func saveText(_ rowId: Int, _ text: String) throws {
    try connection.upsert(.session, keys: ["id": .int(Int64(rowId))], values: ["data": .text(text)])
  }

  func visitors(isFinished: Bool) throws -> [String] {
    guard let row = try connection.query("SELECT names FROM visitors_rows WHERE is_finished = ?", [SQLValue(isFinished)]).first
    else { return [] }
    return JSON.parse(text: row.text("names"))?.strings ?? []
  }

  func saveNames(_ names: [String], isFinished: Bool) throws {
    if names.isEmpty {
      try connection.execute("DELETE FROM visitors_rows WHERE is_finished = ?", [SQLValue(isFinished)])
    } else {
      try connection.upsert(
        .visitors, keys: ["is_finished": SQLValue(isFinished)], values: ["names": .text(JSON(strings: names).text)])
    }
  }

  func sermon(isFinished: Bool) throws -> Sermon? {
    guard let row = try connection.query("SELECT * FROM sermon_rows WHERE is_finished = ?", [SQLValue(isFinished)]).first
    else { return nil }
    return Sermon(
      topic: row.text("topic"), preacher: row.text("preacher"),
      title: row["title"].text.flatMap(PreacherTitle.init(rawValue:)),
      design: CardDesign(rawValue: row.text("design")) ?? .classic,
      pointsMode: PointsMode(rawValue: row.text("points_mode")) ?? .adding,
      points: SermonPoint.listFromJson(JSON.parse(text: row.text("points"))))
  }

  func deleteSermon(isFinished: Bool) throws {
    try connection.execute("DELETE FROM sermon_rows WHERE is_finished = ?", [SQLValue(isFinished)])
  }

  func items(isFinished: Bool) throws -> [SQLRow] {
    try connection.query(
      "SELECT * FROM service_item_rows WHERE is_finished = ? ORDER BY position", [SQLValue(isFinished)])
  }

  func announcements(isFinished: Bool) throws -> [SQLRow] {
    try connection.query("SELECT id FROM announcement_rows WHERE is_finished = ?", [SQLValue(isFinished)])
  }

  func deleteItems(isFinished: Bool) throws {
    try connection.execute("DELETE FROM service_item_rows WHERE is_finished = ?", [SQLValue(isFinished)])
  }

  func insert(_ items: [[String: SQLValue]]) throws {
    for (position, item) in items.enumerated() {
      var values = item
      values["position"] = .int(Int64(position))
      try connection.insert(.serviceItems, values)
    }
  }

  static func storedTitle(_ content: ProjectableContent) -> String? {
    switch content.origin.module {
    case BibleChapter.module, ServiceFile.module: return content.title
    default: return nil
    }
  }

  static func storedFragments(_ content: ProjectableContent) -> String? {
    content.origin.module == ServiceFile.module ? JSON.array(content.fragments.map(fragmentToJson)).text : nil
  }

  static func isReading(_ row: SQLRow) -> Bool { row["section"].text == ServiceSection.reading.rawValue }

  static func copyOf(_ row: SQLRow) -> [String: SQLValue] {
    [
      "module": row["module"], "content_id": row["content_id"], "section": row["section"], "title": row["title"],
      "fragments": row["fragments"], "interval": row["interval"],
    ]
  }

  func contentsOf(_ rows: [SQLRow]) throws -> [ServiceItem] {
    try rows.compactMap { row in
      guard let content = try contentOf(row) else { return nil }
      return ServiceItem(
        section: row["section"].text.flatMap(ServiceSection.init(rawValue:)) ?? ServiceSection.of(content.origin),
        content: content)
    }
  }

  private func contentOf(_ item: SQLRow) throws -> ProjectableContent? {
    let module = item.text("module")
    let contentId = item.text("content_id")
    switch module {
    case Song.module:
      guard let row = try connection.query("SELECT * FROM song_rows WHERE id = ?", [.text(contentId)]).first else {
        return nil
      }
      return Song(id: row.text("id"), title: row.text("title"), lyrics: row.text("lyrics")).toProjectable()
    case Announcement.module:
      guard let row = try connection.query("SELECT * FROM announcement_rows WHERE id = ?", [.text(contentId)]).first
      else { return nil }
      return Announcement(id: row.text("id"), title: row.text("title"), text: row.text("body")).toProjectable()
    case BibleChapter.module:
      guard let title = item["title"].text else { return nil }
      return ProjectableContent(origin: ContentOrigin(module: module, id: contentId), title: title, fragments: [])
    case ServiceFile.module:
      return try fileFrom(item)
    default:
      return nil
    }
  }

  private func fileFrom(_ item: SQLRow) throws -> ProjectableContent? {
    guard let title = item["title"].text, let stored = item["fragments"].text,
      let fragments = JSON.parse(text: stored)?.array
    else { return nil }
    return ProjectableContent(
      origin: ContentOrigin(module: item.text("module"), id: item.text("content_id")), title: title,
      fragments: try fragments.map(fragmentFromJson),
      interval: item["interval"].int.flatMap(SlideInterval.init(rawValue:)))
  }
}
