import Flutter
import UIKit

// the icon on the home screen in one of the colours the app comes with
final class AppIconChanger {
  init(registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "numer/app_icon",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "wear", let name = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      Self.wear(name, result)
    }
  }

  // the first colour is the icon of the app itself and has no name of its own
  private static func wear(_ name: String, _ result: @escaping FlutterResult) {
    let app = UIApplication.shared
    let icons = Bundle.main.object(forInfoDictionaryKey: "CFBundleIcons") as? [String: Any]
    let others = icons?["CFBundleAlternateIcons"] as? [String: Any]
    let wanted = others?[name] == nil ? nil : name
    guard app.supportsAlternateIcons, app.alternateIconName != wanted else {
      result(nil)
      return
    }
    app.setAlternateIconName(wanted) { error in
      result(error.map { FlutterError(code: "icon", message: $0.localizedDescription, details: nil) })
    }
  }
}
