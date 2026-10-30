package app.anx.numer

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

private const val MAX_AT_ONCE = 3

// short sounds that follow the system volume and never stop the music
class TouchSounds(private val context: Context, messenger: BinaryMessenger) {
  private val channel = MethodChannel(messenger, "numer/touch_sounds")
  private val sounds = mutableMapOf<String, Int>()
  private val loaded = mutableSetOf<Int>()
  private val pool = SoundPool.Builder()
    .setMaxStreams(MAX_AT_ONCE)
    .setAudioAttributes(
      AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
        .build()
    )
    .build()

  init {
    // the first press of a kind sounds as soon as it is read
    pool.setOnLoadCompleteListener { _, id, status ->
      if (status == 0 && loaded.add(id)) start(id)
    }
    channel.setMethodCallHandler { call, result ->
      val name = call.arguments as? String
      if (call.method == "play" && name != null) {
        play(name)
        result.success(null)
      } else {
        result.notImplemented()
      }
    }
  }

  private fun play(name: String) {
    val known = sounds[name]
    if (known == null) load(name) else if (known in loaded) start(known)
  }

  private fun load(name: String) {
    val key = FlutterInjector.instance().flutterLoader()
      .getLookupKeyForAsset("assets/sounds/$name.wav")
    try {
      context.assets.openFd(key).use { sounds[name] = pool.load(it, 1) }
    } catch (_: IOException) {
      // a sound that is missing is not worth an error
    }
  }

  private fun start(id: Int) {
    pool.play(id, 1f, 1f, 1, 0, 1f)
  }

  fun release() {
    channel.setMethodCallHandler(null)
    pool.release()
  }
}
