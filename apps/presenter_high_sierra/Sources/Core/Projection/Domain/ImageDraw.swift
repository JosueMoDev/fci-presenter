public struct ImageDraw: Equatable {
  public let image: String?
  public let pending: [String]
}

public func drawImage<Generator: RandomNumberGenerator>(
  images: [String], pending: [String], shown: String?, random: inout Generator
) -> ImageDraw {
  let isNew = { (name: String) in name != shown }
  let round = pending.contains(where: isNew) ? pending : images.shuffled(using: &random)
  let image = round.first(where: isNew)
  return ImageDraw(image: image, pending: round.filter { $0 != image })
}
