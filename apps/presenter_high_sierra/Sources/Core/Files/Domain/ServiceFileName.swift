private let serviceFilePattern = TextPattern(#"^servicio-[0-9a-z-]+\.(pdf|jpg|png|mp4|mov)$"#)

public func newServiceFileName(_ fileExtension: String) -> String { "servicio-\(newId()).\(fileExtension)" }

public func isServiceFileName(_ name: String) -> Bool { serviceFilePattern.hasMatch(name) }
