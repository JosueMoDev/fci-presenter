import CoreGraphics
import IOKit

enum WiredDisplays {
  private struct Identity: Equatable {
    let vendor: Int
    let product: Int
  }

  static func contains(_ display: CGDirectDisplayID) -> Bool {
    let identity = Identity(
      vendor: Int(CGDisplayVendorNumber(display)),
      product: Int(CGDisplayModelNumber(display)))
    return identities().contains(identity)
  }

  private static func identities() -> [Identity] {
    services(named: "IOMobileFramebuffer").compactMap { properties in
      let attributes = properties["DisplayAttributes"] as? [String: Any]
      let product = attributes?["ProductAttributes"] as? [String: Any]
      return identity(product?["LegacyManufacturerID"], product?["ProductID"])
    }
      + services(named: "IODisplayConnect", includesChildren: true).compactMap { properties in
        identity(properties["DisplayVendorID"], properties["DisplayProductID"])
      }
  }

  private static func identity(_ vendor: Any?, _ product: Any?) -> Identity? {
    guard let vendor = vendor as? Int, let product = product as? Int else { return nil }
    return Identity(vendor: vendor, product: product)
  }

  private static func services(
    named name: String, includesChildren: Bool = false
  ) -> [[String: Any]] {
    var iterator: io_iterator_t = 0
    guard IOServiceGetMatchingServices(0, IOServiceMatching(name), &iterator) == KERN_SUCCESS
    else { return [] }
    defer { IOObjectRelease(iterator) }
    var found: [[String: Any]] = []
    while case let service = IOIteratorNext(iterator), service != 0 {
      found.append(properties(of: service))
      if includesChildren {
        var child: io_registry_entry_t = 0
        if IORegistryEntryGetChildEntry(service, kIOServicePlane, &child) == KERN_SUCCESS {
          found.append(properties(of: child))
          IOObjectRelease(child)
        }
      }
      IOObjectRelease(service)
    }
    return found
  }

  private static func properties(of entry: io_registry_entry_t) -> [String: Any] {
    var result: Unmanaged<CFMutableDictionary>?
    guard IORegistryEntryCreateCFProperties(entry, &result, kCFAllocatorDefault, 0) == KERN_SUCCESS
    else { return [:] }
    return result?.takeRetainedValue() as? [String: Any] ?? [:]
  }
}
