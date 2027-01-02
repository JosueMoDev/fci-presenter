public enum BackgroundMotion: String, CaseIterable {
  case bars, wave, circle, mirror
}

public enum CardDesign: String, CaseIterable {
  case classic, side, corner, right, twoLines, top
}

public enum CommandOrigin: String {
  case `operator`
}

public enum FragmentLayout: String, CaseIterable {
  case full, lowerCard, clock, clockEnding, point, visitors
}

public enum OccasionAnimation: String, CaseIterable {
  case confetti, snow, hearts, flowers, ties, applause, balloons, fireworks, stars, softLights,
    blueAndWhite
}

public enum OutputConnection: String, CaseIterable {
  case cable, airPlay, sidecar
}

public enum OutputDevice: String, CaseIterable {
  case monitor, tablet
}

public enum ProjectionMode: String, CaseIterable {
  case normal, black, textHidden
}

public enum PointsMode: String, CaseIterable {
  case oneByOne, adding, together
}
