public struct ServicePlan: Hashable {
  public let items: [ServiceItem]
  public let welcome: String
  public let sermon: Sermon
  public let visitors: Visitors
  public let canRecover: Bool

  public init(
    items: [ServiceItem] = [], welcome: String = defaultWelcome, sermon: Sermon = Sermon(),
    visitors: Visitors = Visitors(), canRecover: Bool = false
  ) {
    self.items = items
    self.welcome = welcome
    self.sermon = sermon
    self.visitors = visitors
    self.canRecover = canRecover
  }

  public func with(
    items: [ServiceItem]? = nil, welcome: String? = nil, sermon: Sermon? = nil, visitors: Visitors? = nil,
    canRecover: Bool? = nil
  ) -> ServicePlan {
    ServicePlan(
      items: items ?? self.items, welcome: welcome ?? self.welcome, sermon: sermon ?? self.sermon,
      visitors: visitors ?? self.visitors, canRecover: canRecover ?? self.canRecover)
  }

  public var isEmpty: Bool { items.isEmpty && sermon.isEmpty && visitors.names.isEmpty }

  public var reading: ProjectableContent? { itemsIn(.reading).first?.content }

  public func isReady(_ step: ServiceStep) -> Bool {
    switch step {
    case .welcome, .announcements: return true
    case .reading: return reading != nil
    case .music: return !itemsIn(.music).isEmpty
    case .sermon: return sermon.isComplete
    case .files: return !itemsIn(.files).isEmpty
    }
  }

  public func withReading(_ reading: ProjectableContent) -> ServicePlan {
    withSection(.reading, [ServiceItem(section: .reading, content: reading)])
  }

  public func itemsIn(_ section: ServiceSection) -> [ServiceItem] { items.filter { $0.section == section } }

  public func add(_ content: ProjectableContent) -> ServicePlan {
    if listed.contains(where: { $0.content.origin == content.origin }) { return self }
    var others: [ServiceItem] = []
    var added = content
    var position: Int?
    for item in items {
      let joined = item.section == .reading ? nil : joinReferences(item.content, added)
      if let joined = joined {
        if position == nil { position = others.count }
        added = joined
      } else {
        others.append(item)
      }
    }
    others.insert(ServiceItem.inItsSection(added), at: position ?? others.count)
    return with(items: others)
  }

  private var listed: [ServiceItem] { items.filter { $0.section != .reading } }

  public func holderOf(_ reference: ProjectableContent) -> ProjectableContent? {
    listed.map { $0.content }.first { joinReferences($0, reference) == $0 }
  }

  public func removeAt(_ section: ServiceSection, _ index: Int) -> ServicePlan {
    var sectionItems = itemsIn(section)
    sectionItems.remove(at: index)
    return withSection(section, sectionItems)
  }

  public func move(_ section: ServiceSection, _ from: Int, _ to: Int) -> ServicePlan {
    var sectionItems = itemsIn(section)
    let moved = sectionItems.remove(at: from)
    sectionItems.insert(moved, at: to)
    return withSection(section, sectionItems)
  }

  public func refresh(_ content: ProjectableContent) -> ServicePlan {
    with(items: items.map { $0.content.origin == content.origin ? $0.with(content: content) : $0 })
  }

  public func forget(_ origin: ContentOrigin) -> ServicePlan {
    with(items: items.filter { $0.content.origin != origin })
  }

  private func withSection(_ changed: ServiceSection, _ sectionItems: [ServiceItem]) -> ServicePlan {
    with(items: ServiceSection.allCases.flatMap { $0 == changed ? sectionItems : itemsIn($0) })
  }
}
