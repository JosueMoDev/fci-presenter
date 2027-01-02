import AppKit
import Core

public final class ContentLibraryView: LiveView {
  public let search: LibrarySearchField
  public let table: MarkableTable
  private let heading = AppLabel("", font: AppFont.regular(14), color: { $0.mutedText })
  private let message = AppLabel("", font: AppFont.regular(14), color: { $0.mutedText }, lines: 0)
  private let results = FlippedView()
  private let section: LibrarySection
  private let queries: LibraryQueries
  private let emptyText: String

  public init(
    screen: Screen, section: LibrarySection, searchHint: String, emptyText: String, createLabel: String,
    onCreate: @escaping () -> Void, extraAction: NSView? = nil, makeRow: @escaping (Int, NSView?) -> NSView
  ) {
    self.section = section
    queries = screen.context.queries
    self.emptyText = emptyText
    search = LibrarySearchField(section: section, queries: screen.context.queries, hint: searchHint)
    table = MarkableTable(marks: screen.context.marks, makeRow: makeRow)
    super.init(frame: .zero)
    table.searchField = search.field
    message.alignment = .center
    results.translatesAutoresizingMaskIntoConstraints = false
    _ = results.pin(table)
    results.addSubview(message)
    NSLayoutConstraint.activate([
      message.centerYAnchor.constraint(equalTo: results.centerYAnchor),
      message.leadingAnchor.constraint(equalTo: results.leadingAnchor, constant: Spacing.medium),
      message.trailingAnchor.constraint(equalTo: results.trailingAnchor, constant: -Spacing.medium),
    ])
    let create = AppButton(createLabel, kind: .outlined, icon: .add, onPress: onCreate)
    let footer = NSStackView(views: [create] + (extraAction.map { [$0] } ?? []))
    footer.distribution = .fillEqually
    footer.spacing = Spacing.small
    footer.translatesAutoresizingMaskIntoConstraints = false
    let headingRow = FlippedView()
    headingRow.translatesAutoresizingMaskIntoConstraints = false
    _ = headingRow.pin(heading, Insets.symmetric(horizontal: Spacing.medium))
    let searchRow = FlippedView()
    searchRow.translatesAutoresizingMaskIntoConstraints = false
    _ = searchRow.pin(search, Insets.all(Spacing.medium))
    let footerRow = FlippedView()
    footerRow.translatesAutoresizingMaskIntoConstraints = false
    _ = footerRow.pin(footer, Insets.all(Spacing.medium))
    let parts = [searchRow, headingRow, results, footerRow]
    for part in parts { addSubview(part) }
    NSLayoutConstraint.activate(
      parts.flatMap { [$0.leadingAnchor.constraint(equalTo: leadingAnchor), $0.trailingAnchor.constraint(equalTo: trailingAnchor)] }
        + [
          searchRow.topAnchor.constraint(equalTo: topAnchor),
          headingRow.topAnchor.constraint(equalTo: searchRow.bottomAnchor),
          results.topAnchor.constraint(equalTo: headingRow.bottomAnchor, constant: Spacing.small),
          footerRow.topAnchor.constraint(equalTo: results.bottomAnchor),
          footerRow.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
  }

  public required init?(coder: NSCoder) { nil }

  public func show(heading text: String, items: [Markable], count: Int?, hasFailed: Bool = false) {
    heading.setText(text)
    let query = queries.query(section)
    table.show(items, count: count ?? 0, query: query)
    guard let count = count else {
      message.setText(hasFailed ? "No se pudo abrir la biblioteca." : "")
      table.isHidden = true
      message.isHidden = !hasFailed
      return
    }
    let isSearching = !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    message.setText(isSearching ? "Sin resultados" : emptyText)
    message.isHidden = count > 0
    table.isHidden = count == 0
  }
}
