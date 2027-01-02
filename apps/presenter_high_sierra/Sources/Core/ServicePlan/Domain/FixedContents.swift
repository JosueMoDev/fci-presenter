public let defaultWelcome = "Bienvenidos a Fraternidad Cristiana"
public let welcomeOrigin = ContentOrigin(module: "service", id: "welcome")
public let offeringAnnouncement = Announcement(
  id: "offering", title: "Ofrendas y diezmos", text: "Ofrendas y diezmos")

public func welcomeContent(_ text: String) -> ProjectableContent {
  ProjectableContent(
    origin: welcomeOrigin, title: "Bienvenida", fragments: [Fragment(id: "welcome", text: text.trimmed())])
}
