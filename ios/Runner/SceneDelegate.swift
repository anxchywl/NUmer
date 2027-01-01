import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    applyPersistedTheme()
  }

  private func applyPersistedTheme() {
    let prefs = UserDefaults.standard
    let stored = prefs.string(forKey: "flutter.themeMode") ?? prefs.string(forKey: "themeMode")

    switch stored {
    case "light":
      window?.overrideUserInterfaceStyle = .light
    case "dark":
      window?.overrideUserInterfaceStyle = .dark
    default:
      window?.overrideUserInterfaceStyle = .unspecified
    }
  }
}
