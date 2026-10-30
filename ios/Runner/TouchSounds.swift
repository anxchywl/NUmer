import AudioToolbox
import Flutter

// short sounds the ring switch mutes and that never stop the music
final class TouchSounds {
  private let registrar: FlutterPluginRegistrar
  private var sounds: [String: SystemSoundID] = [:]

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
    let channel = FlutterMethodChannel(
      name: "numer/touch_sounds",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [self] call, result in
      guard call.method == "play", let name = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      if let sound = sound(name) { AudioServicesPlaySystemSound(sound) }
      result(nil)
    }
  }

  private func sound(_ name: String) -> SystemSoundID? {
    if let known = sounds[name] { return known }
    let key = registrar.lookupKey(forAsset: "assets/sounds/\(name).wav")
    guard let path = Bundle.main.path(forResource: key, ofType: nil) else { return nil }
    var id: SystemSoundID = 0
    let status = AudioServicesCreateSystemSoundID(URL(fileURLWithPath: path) as CFURL, &id)
    guard status == kAudioServicesNoError else { return nil }
    sounds[name] = id
    return id
  }
}
