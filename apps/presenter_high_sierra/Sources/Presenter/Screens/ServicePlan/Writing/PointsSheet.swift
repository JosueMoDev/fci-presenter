import AppKit
import Core

public func showPoints(in window: NSWindow?, context: AppContext, at pointId: String?) {
  let writing = PointsWriting(sermon: context.servicePlan.state.plan.sermon, at: pointId)
  let passages = CitedPassages(source: context.bible.source, wantedVersion: context.settings.state.versionId)
  let editor = PointsEditorView(writing: writing)
  let notices = CitationNoticesView(context: context, passages: passages)
  let preview = PointsPreviewView(context: context, writing: writing)
  let count = AppLabel("", font: AppFont.body, color: { $0.mutedText })
  var sheet: QuestionSheet?
  let cancel = AppButton("Cancelar", kind: .outlined) { sheet?.close() }
  cancel.setAccessibilityIdentifier("cancel-points")
  let save = AppButton("Guardar", kind: .filled) { [weak context] in
    guard let context = context else { return }
    let written = writing.sermon
    context.changeSermon { $0.with(pointsMode: written.pointsMode, points: written.points) }
    context.showSavedPoints()
    addVerses(context, written.points, notices.accepted, passages)
    sheet?.close()
  }
  save.setAccessibilityIdentifier("save-points")
  let refresh = {
    let points = writing.sermon.points
    count.setText(points.isEmpty ? "Sin puntos" : points.count == 1 ? "1 punto" : "\(points.count) puntos")
    editor.refresh()
    preview.refresh()
    notices.points = points
    notices.refresh()
  }
  writing.onChange = refresh
  passages.onChange = { notices.refresh() }
  writing.onLeave = { _ = sheet?.makeFirstResponder(cancel) }
  refresh()
  let left = stretchedColumn([editor, notices], spacing: 12)
  let content = TwoColumns(left: left, right: preview, minWidth: 820, leftFlex: 616, rightFlex: 432)
  let created = QuestionSheet(
    icon: nil, title: "Puntos de la predicación", detail: "Cada renglón es un punto. Puedes pegarlos todos desde WhatsApp o Word.",
    content: content, actions: [cancel, save], sideAction: count, width: 1120)
  created.onCancel = { sheet?.close() }
  sheet = created
  created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark) {
    writing.onChange = nil
    writing.onLeave = nil
    passages.onChange = nil
    sheet = nil
  }
  writing.focusActive()
}

private func addVerses(_ context: AppContext, _ points: [SermonPoint], _ accepted: [WrittenCitation], _ passages: CitedPassages) {
  let cited = citationsInPoints(points, accepted.map { $0.book })
  let verses = accepted.filter { cited.contains($0) }.compactMap { passages.passage($0) }
  let steps = verses.map { verse in { [weak context] () -> Deferred<Void> in context?.servicePlan.add(verse) ?? .value(()) } }
  Deferred.sequence(steps).onValue { _ in }
}
