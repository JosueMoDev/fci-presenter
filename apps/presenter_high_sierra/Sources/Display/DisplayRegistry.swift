import CoreGraphics
import IOKit
import IOKit.graphics

struct DisplayIdentity: Equatable {
  let vendor: Int
  let product: Int

  init(vendor: Int, product: Int) {
    self.vendor = vendor
    self.product = product
  }

  init(_ display: CGDirectDisplayID) {
    vendor = Int(CGDisplayVendorNumber(display))
    product = Int(CGDisplayModelNumber(display))
  }
}

enum DisplayRegistry {
  static func isWired(_ display: CGDirectDisplayID) -> Bool {
    wiredIdentities().contains(DisplayIdentity(display))
  }

  static func name(of display: CGDirectDisplayID) -> String? {
    let wanted = DisplayIdentity(display)
    var found: String?
    forEachService(named: "IODisplayConnect") { service in
      guard found == nil,
        let info = IODisplayCreateInfoDictionary(service, IOOptionBits(kIODisplayOnlyPreferredName))?
          .takeRetainedValue() as? [String: Any],
        identity(info[kDisplayVendorID], info[kDisplayProductID]) == wanted,
        let names = info[kDisplayProductName] as? [String: String]
      else { return }
      found = names.values.first
    }
    return found
  }

  private static func wiredIdentities() -> [DisplayIdentity] {
    var identities: [DisplayIdentity] = []
    forEachService(named: "IOMobileFramebuffer") { service in
      let attributes = properties(of: service)["DisplayAttributes"] as? [String: Any]
      let product = attributes?["ProductAttributes"] as? [String: Any]
      if let found = identity(product?["LegacyManufacturerID"], product?["ProductID"]) { identities.append(found) }
    }
    forEachService(named: "IODisplayConnect") { service in
      var entries = [properties(of: service)]
      var child: io_registry_entry_t = 0
      if IORegistryEntryGetChildEntry(service, kIOServicePlane, &child) == KERN_SUCCESS {
        entries.append(properties(of: child))
        IOObjectRelease(child)
      }
      for entry in entries {
        if let found = identity(entry["DisplayVendorID"], entry["DisplayProductID"]) { identities.append(found) }
      }
    }
    return identities
  }

  private static func identity(_ vendor: Any?, _ product: Any?) -> DisplayIdentity? {
    guard let vendor = vendor as? Int, let product = product as? Int else { return nil }
    return DisplayIdentity(vendor: vendor, product: product)
  }

  private static func forEachService(named name: String, _ visit: (io_service_t) -> Void) {
    var iterator: io_iterator_t = 0
    guard IOServiceGetMatchingServices(kIOMasterPortDefault, IOServiceMatching(name), &iterator) == KERN_SUCCESS else {
      return
    }
    defer { IOObjectRelease(iterator) }
    var service = IOIteratorNext(iterator)
    while service != 0 {
      visit(service)
      IOObjectRelease(service)
      service = IOIteratorNext(iterator)
    }
  }

  private static func properties(of entry: io_registry_entry_t) -> [String: Any] {
    var result: Unmanaged<CFMutableDictionary>?
    guard IORegistryEntryCreateCFProperties(entry, &result, kCFAllocatorDefault, 0) == KERN_SUCCESS else {
      return [:]
    }
    return result?.takeRetainedValue() as? [String: Any] ?? [:]
  }
}
