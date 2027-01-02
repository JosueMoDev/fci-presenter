import Foundation

private let markStart = 4
private let brandStart = 8
private let brandEnd = 12
private let fileTypeMark = "ftyp"
private let quickTime = "qt  "
private let imageBrands: Set<String> = [
  "heic", "heix", "heim", "heis", "hevc", "hevx", "mif1", "msf1", "avif", "avis",
]

public func videoExtensionOf(_ head: Data) -> String? {
  let bytes = [UInt8](head)
  if bytes.count < brandEnd { return nil }
  let mark = String(decoding: bytes[markStart..<brandStart].map { UInt16($0) }, as: UTF16.self)
  let brand = String(decoding: bytes[brandStart..<brandEnd].map { UInt16($0) }, as: UTF16.self)
  if mark != fileTypeMark || imageBrands.contains(brand) { return nil }
  return brand == quickTime ? "mov" : "mp4"
}
