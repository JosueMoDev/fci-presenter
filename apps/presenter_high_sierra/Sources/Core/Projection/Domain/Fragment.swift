public struct Fragment: Hashable {
  public let id: String
  public let text: String
  public let citation: String?
  public let attribution: String?
  public let layout: FragmentLayout
  public let picture: Picture?
  public let video: String?
  public let names: [String]
  public let design: CardDesign
  public let points: PointsSlide?

  public init(
    id: String,
    text: String,
    citation: String? = nil,
    attribution: String? = nil,
    layout: FragmentLayout = .full,
    picture: Picture? = nil,
    video: String? = nil,
    names: [String] = [],
    design: CardDesign = .classic,
    points: PointsSlide? = nil
  ) {
    self.id = id
    self.text = text
    self.citation = citation
    self.attribution = attribution
    self.layout = layout
    self.picture = picture
    self.video = video
    self.names = names
    self.design = design
    self.points = points
  }

  public func with(
    id: String? = nil,
    text: String? = nil,
    citation: String?? = nil,
    attribution: String?? = nil,
    layout: FragmentLayout? = nil,
    picture: Picture?? = nil,
    video: String?? = nil,
    names: [String]? = nil,
    design: CardDesign? = nil,
    points: PointsSlide?? = nil
  ) -> Fragment {
    Fragment(
      id: id ?? self.id,
      text: text ?? self.text,
      citation: citation ?? self.citation,
      attribution: attribution ?? self.attribution,
      layout: layout ?? self.layout,
      picture: picture ?? self.picture,
      video: video ?? self.video,
      names: names ?? self.names,
      design: design ?? self.design,
      points: points ?? self.points)
  }
}
