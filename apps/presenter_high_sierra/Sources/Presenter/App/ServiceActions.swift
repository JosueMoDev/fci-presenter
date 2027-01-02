import Core
import Foundation

private let minOutputsToChoose = 2

extension AppContext {
  public var isProjectingSomewhere: Bool { !outputs.state.projecting.isEmpty }

  public var canChooseOutput: Bool { outputs.state.projecting.count >= minOutputsToChoose }

  public func canStop(_ content: ProjectableContent, fragment: Fragment? = nil, stopsWhenLive: Bool = false) -> Bool {
    stopsWhenLive
      ? isRowLive(projection.state, content, fragment)
      : isProjectingSomewhere && isShownIn(projection.state, content, fragment)
  }

  public func openAndProject(_ content: ProjectableContent, _ fragment: Fragment) {
    workspace.open(content)
    projection.project(content, fragment)
  }

  public func addToService(_ content: ProjectableContent) {
    servicePlan.add(content)
    let plan = servicePlan.state.plan
    let holder = plan.holderOf(content) ?? plan.items.map { $0.content }.first { $0.origin == content.origin }
    notify(holder.map { "En Mi servicio: \($0.title)" } ?? "No se pudo agregar al servicio.")
  }

  @discardableResult
  public func playOrStop(_ content: ProjectableContent, fragment: Fragment? = nil, stopsWhenLive: Bool = false)
    -> Deferred<Void>
  {
    if canStop(content, fragment: fragment, stopsWhenLive: stopsWhenLive) {
      projection.clear()
      return .value(())
    }
    return playEverywhere({ content }, fragment: fragment).then { [weak self] _ -> Deferred<Void> in
      guard let self = self else { return .value(()) }
      let opens =
        content.origin.module == ServiceFile.module && !ServiceFile.isVideo(content)
        && isLiveIn(self.projection.state, content.origin)
      return opens ? self.openItem(content) : .value(())
    }
  }

  public func playEverywhere(_ latest: @escaping () -> ProjectableContent, fragment: Fragment? = nil) -> Deferred<Bool> {
    let current = outputs.state
    if isProjectingSomewhere || !current.busyIds.isEmpty { return projectItem(latest(), fragment: fragment) }
    if current.connected.isEmpty {
      return projectItem(latest(), fragment: fragment).map { [weak self] hasProjected in
        if hasProjected { self?.notify("No hay pantallas conectadas. Queda listo en el panel.") }
        return hasProjected
      }
    }
    guard let prompts = prompts else { return .value(false) }
    return prompts.askWhereToTurnOn(title: latest().title).then { [weak self] target -> Deferred<Bool> in
      guard let self = self, let target = target else { return .value(false) }
      let content = latest()
      let shown: Deferred<Bool> =
        self.showAgain(content, fragment) ? .value(true) : self.projectItem(content, fragment: fragment)
      return shown.map { [weak self] isShown in
        guard isShown, let self = self else { return false }
        self.turnOn(target)
        return true
      }
    }
  }

  @discardableResult
  public func chooseAndProject(_ content: ProjectableContent, fragment: Fragment? = nil) -> Deferred<Bool> {
    chooseAndProjectLatest({ content }, fragment: fragment)
  }

  public func chooseAndProjectLatest(_ latest: @escaping () -> ProjectableContent, fragment: Fragment? = nil)
    -> Deferred<Bool>
  {
    guard canChooseOutput, let prompts = prompts else { return .value(false) }
    return prompts.askWhereToProject(title: latest().title).then { [weak self] target -> Deferred<Bool> in
      guard let self = self, let target = target else { return .value(false) }
      if let outputId = target.outputId { return self.projectItemIn(latest(), outputId, fragment: fragment) }
      return self.projectItem(latest(), fragment: fragment, releasesApart: true)
    }
  }

  public func projectItem(_ content: ProjectableContent, fragment: Fragment? = nil, releasesApart: Bool = false)
    -> Deferred<Bool>
  {
    loadAndProject(content, wanted: fragment, stateOf: { [weak self] in self?.projection.state }) {
      [weak self] loaded, chosen in
      self?.projection.project(loaded, chosen)
      if releasesApart { self?.apart.releaseAll() }
    }
  }

  public func projectItemIn(_ content: ProjectableContent, _ outputId: String, fragment: Fragment? = nil) -> Deferred<Bool> {
    loadAndProject(
      content, wanted: fragment, slideshow: outputId, stateOf: { [weak self] in self?.apart.state[outputId]?.projection }
    ) { [weak self] loaded, chosen in self?.apart.project(outputId, loaded, chosen) }
  }

  @discardableResult
  public func openItem(_ content: ProjectableContent) -> Deferred<Void> {
    guard let passage = passageOf(content.origin) else {
      workspace.open(content)
      return .value(())
    }
    return bible.openVerse(passage).map { [weak self] _ in
      if let failure = self?.bible.state.failure { self?.notify(bibleFailureText(failure)) }
    }
  }

  public func removeItem(_ item: ServiceItem, _ index: Int) {
    if isLiveIn(projection.state, item.content.origin) { projection.clear() }
    let origin = item.content.origin
    let removal = servicePlan.removeAt(item.section, index)
    guard origin.module == Announcement.module else { return }
    let announcements = ports.announcements
    removal.then { _ in announcements.delete(origin.id) }.onValue { _ in }
  }

  public func askAndRemove(_ item: ServiceItem, _ index: Int) {
    guard isLiveIn(projection.state, item.content.origin), let prompts = prompts else { return removeItem(item, index) }
    prompts.askConfirmation(
      icon: .trash, title: "¿Quitar \"\(item.content.title)\"?",
      message: "Está en vivo. Las pantallas quedarán solo con el fondo.", confirmLabel: "Quitar"
    ).onValue { [weak self] isConfirmed in
      if isConfirmed { self?.removeItem(item, index) }
    }
  }

  public func clearScreen() {
    let cleared = projection.state.liveContent?.origin ?? workspace.state.content?.origin
    lineNumber.discard()
    projection.clear()
    guard let origin = cleared else { return }
    guard origin.module == BibleChapter.module else {
      workspace.closeWhere { $0 == origin }
      return
    }
    if let chapter = bible.state.chapter, chapter.isSameReadingAs(origin) { bible.returnToStart() }
  }

  public func changeInterval(_ group: ProjectableContent, _ interval: SlideInterval?) {
    let changed = group.with(interval: .some(interval))
    updateGroup(changed)
    apart.replace(changed)
  }

  public func updateGroup(_ group: ProjectableContent) {
    let live = projection.state
    if live.liveContent?.origin == group.origin, let liveId = live.liveFragment?.id { projection.replace(group, liveId) }
    workspace.open(group)
    servicePlan.update(group)
  }

  public func startWithWelcome() {
    let live = projection.state.liveContent?.origin
    let content = welcomeContent(servicePlan.state.plan.welcome)
    guard let fragment = content.fragments.first else { return }
    if live == nil { projection.project(content, fragment) }
    if live == welcomeOrigin { projection.replace(content, fragment.id) }
  }

  public var hasUnfinishedService: Bool {
    let live = projection.state.liveContent?.origin
    return !servicePlan.state.plan.isEmpty || (live != nil && live != welcomeOrigin)
  }

  public func changeSermon(_ edit: (Sermon) -> Sermon) {
    servicePlan.writeSermon(edit(servicePlan.state.plan.sermon))
  }

  public func showSavedPoints() {
    let sermon = servicePlan.state.plan.sermon
    updateLive(Sermon.pointsOrigin) { live, shown in sermon.pointsAfter(live, shown) }
  }

  public func showCardDesign(_ design: CardDesign) {
    updateLive(Sermon.origin) { live, shown in (live.with(fragments: [shown.with(design: design)]), shown.id) }
  }

  public func followLivePoints() {
    updateLive(Sermon.pointsOrigin) { [weak self] live, shown in
      guard let sermon = self?.servicePlan.state.plan.sermon, let after = sermon.pointsAfter(live, shown),
        after.fragmentId == shown.id
      else { return nil }
      return (after.content.keeping(shown), after.fragmentId)
    }
  }

  public func changeVisitorsPace(passesAlone: Bool) {
    let current = servicePlan.state.plan.visitors
    guard current.passesAlone != passesAlone else { return }
    let visitors = current.with(passesAlone: passesAlone)
    servicePlan.writeVisitors(visitors)
    let live = projection.state
    if let content = live.liveContent, let fragment = live.liveFragment, content.origin == Visitors.origin {
      projection.replace(content.with(interval: .some(visitors.interval)), fragment.id)
      slideshow.start()
    }
    apart.changeInterval(Visitors.origin, visitors.interval)
    for (id, one) in apart.state where one.projection.liveContent?.origin == Visitors.origin { slideshow.start(id) }
  }

  public func addVerseToService(_ chapter: BibleChapter, _ verse: Int) {
    guard let reference = chapter.serviceReference(verse) else { return }
    bible.select(verse)
    addToService(reference)
  }

  public func useBibleVersion(_ version: BibleVersion) {
    bible.useVersion(version).onValue { [weak self] isLiveCurrent in
      guard let self = self else { return }
      let failure = self.bible.state.failure
      let isFailureShown = self.workspace.state.section == .bible
      if let failure = failure, !isFailureShown {
        self.notify(bibleFailureText(failure))
      } else if !isLiveCurrent {
        self.notify("Ese versículo no está en \(version.abbreviation). La pantalla sigue como estaba.")
      }
    }
  }

  @discardableResult
  public func choosePassage(confirmLabel: String, onChosen: @escaping (ProjectableContent) -> Void) -> Deferred<Void> {
    bible.ready.then { [weak self] _ -> Deferred<Void> in
      guard let self = self else { return .value(()) }
      let state = self.bible.state
      guard state.version != nil, !state.books.isEmpty else {
        self.notify(bibleFailureText(state.failure ?? .unavailable))
        return .value(())
      }
      return (self.prompts?.showPassagePicker(confirmLabel: confirmLabel) ?? .value(nil)).map { chosen in
        if let chosen = chosen { onChosen(chosen) }
      }
    }
  }

  public func choosePassageFor(_ step: ServiceStep) -> Deferred<Void>? {
    switch step {
    case .reading: return choosePassage(confirmLabel: "Usar como lectura") { [weak self] in self?.servicePlan.useAsReading($0) }
    case .sermon: return choosePassage(confirmLabel: "Agregar") { [weak self] in self?.servicePlan.add($0) }
    case .welcome, .music, .announcements, .files: return nil
    }
  }

  public var canProjectClock: Bool {
    let isLive = projection.state.liveContent?.origin == ServiceClock.origin
    let needsOutput = !outputs.state.connected.isEmpty && !isProjectingSomewhere
    return !isLive || needsOutput
  }

  public func projectClock() {
    playEverywhere({ [clock] in clock.content() }).onValue { [clock] isShown in if isShown { clock.start() } }
  }

  public func projectClockIn() {
    chooseAndProjectLatest({ [clock] in clock.content() }).onValue { [clock] isShown in if isShown { clock.start() } }
  }

  private func updateLive(_ origin: ContentOrigin, _ change: @escaping LiveChange) {
    projection.update(origin, change)
    apart.update(origin, change)
  }

  private func showAgain(_ content: ProjectableContent, _ wanted: Fragment?) -> Bool {
    let state = projection.state
    guard let live = state.liveContent, let fragment = state.liveFragment, isShownIn(state, content, wanted) else {
      return false
    }
    projection.project(live, fragment)
    slideshow.start()
    return true
  }

  private func turnOn(_ target: ProjectionTarget) {
    let current = outputs.state
    for output in current.connected where target.outputId == nil || target.outputId == output.id {
      if !current.openIds.contains(output.id) { outputs.toggle(output) }
    }
  }

  private func loadAndProject(
    _ content: ProjectableContent, wanted: Fragment?, slideshow slideshowId: String = generalSlideshow,
    stateOf: @escaping () -> ProjectionState?, project: @escaping (ProjectableContent, Fragment) -> Void
  ) -> Deferred<Bool> {
    let projectFirst = { (loaded: ProjectableContent) -> Bool in
      guard let fragment = wanted ?? loaded.fragments.first else { return false }
      project(loaded, fragment)
      return true
    }
    let before = stateOf()
    if let picture = content.fragments.first?.picture {
      let canOpen = pictures.general?.load(picture, isWanted: { true }).map { $0 != nil } ?? .value(false)
      return canOpen.map { [weak self] isOpen in
        guard let self = self else { return false }
        guard isOpen else {
          self.notify("No se encuentra \(content.title).")
          return false
        }
        guard stateOf() == before else { return false }
        _ = projectFirst(content)
        self.slideshow.start(slideshowId)
        return true
      }
    }
    if let file = content.fragments.first?.video {
      return video.prepare(file).map { [weak self] isReady in
        guard let self = self else { return false }
        guard isReady else {
          self.notify("No se puede abrir \(content.title).")
          return false
        }
        guard stateOf() == before else {
          self.video.forget()
          return false
        }
        let wasLive = self.video.state.file == file
        _ = projectFirst(content)
        if wasLive { self.video.restart() }
        return true
      }
    }
    guard let passage = passageOf(content.origin) else { return .value(projectFirst(content)) }
    return loadPassage(ports.bibles, passage).map { [weak self] result in
      switch result {
      case .success(let loaded): return stateOf() == before && projectFirst(loaded)
      case .failure(let reason):
        self?.notify(bibleFailureText(reason))
        return false
      }
    }
  }
}

public enum AddedAnnouncement {
  case added, empty, repeated, failed
}

extension AppContext {
  public func addAnnouncement(_ text: String) -> Deferred<AddedAnnouncement> {
    let written = announcementKey(text)
    guard !written.isEmpty else { return .value(.empty) }
    let plan = servicePlan.state.plan
    let contents = [offeringAnnouncement.toProjectable()] + plan.itemsIn(.announcements).map { $0.content }
    let isRepeated = contents.contains { content in
      [content.title, content.fragments.map { $0.text }.joined(separator: " ")].contains { announcementKey($0) == written }
    }
    guard !isRepeated else { return .value(.repeated) }
    return SaveAnnouncement(ports.announcements)(text: text).then { [weak self] result -> Deferred<AddedAnnouncement> in
      switch result {
      case .success(let saved):
        return (self?.servicePlan.add(saved.toProjectable()) ?? .value(())).map { .added }
      case .failure:
        return .value(.failed)
      }
    }.recover { _ in .failed }
  }

  private func announcementKey(_ text: String) -> String {
    let words = searchWords(text)
    return words.isEmpty ? text.trimmingCharacters(in: .whitespacesAndNewlines) : words.joined(separator: " ")
  }
}
