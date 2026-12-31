import Cocoa
import FlutterMacOS

final class OperatorRegistrar: NSObject, FlutterPluginRegistrar {
  private let base: FlutterPluginRegistrar
  private weak var controller: FlutterViewController?

  init(plugin: String, controller: FlutterViewController) {
    base = controller.registrar(forPlugin: plugin)
    self.controller = controller
  }

  var view: NSView? { controller?.view }
  var viewController: NSViewController? { controller }
  var engineIdentifier: Int64 { base.engineIdentifier }
  var messenger: FlutterBinaryMessenger { base.messenger }
  var textures: FlutterTextureRegistry { base.textures }

  func addMethodCallDelegate(_ delegate: FlutterPlugin, channel: FlutterMethodChannel) {
    base.addMethodCallDelegate(delegate, channel: channel)
  }

  func addApplicationDelegate(_ delegate: FlutterAppLifecycleDelegate) {
    base.addApplicationDelegate(delegate)
  }

  func register(_ factory: FlutterPlatformViewFactory, withId factoryId: String) {
    base.register(factory, withId: factoryId)
  }

  func publish(_ value: NSObject) {
    base.publish(value)
  }

  func valuePublished(byPlugin pluginKey: String) -> NSObject? {
    base.valuePublished(byPlugin: pluginKey)
  }

  func lookupKey(forAsset asset: String) -> String {
    base.lookupKey(forAsset: asset)
  }

  func lookupKey(forAsset asset: String, fromPackage package: String) -> String {
    base.lookupKey(forAsset: asset, fromPackage: package)
  }
}
