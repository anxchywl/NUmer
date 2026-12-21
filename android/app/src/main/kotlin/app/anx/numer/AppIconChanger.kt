package app.anx.numer

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

class AppIconChanger(private val context: Context, messenger: BinaryMessenger) {
  private val channel = MethodChannel(messenger, "numer/app_icon")
  private val packages = context.packageManager

  init {
    channel.setMethodCallHandler { call, result ->
      val name = call.arguments as? String
      if (call.method == "wear" && name != null) {
        wear(name)
        result.success(null)
      } else {
        result.notImplemented()
      }
    }
  }

  fun release() = channel.setMethodCallHandler(null)

  private fun wear(name: String) {
    val all = aliases()
    val wanted = all.firstOrNull { it.className.endsWith(".$name") } ?: usual
    val changes = iconChanges(all.filter(::isOn), wanted)
    if (changes.isEmpty()) return
    val flags = PackageManager.DONT_KILL_APP
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      packages.setComponentEnabledSettings(changes.map { (alias, state) ->
        PackageManager.ComponentEnabledSetting(alias, state, flags)
      })
    } else {
      for ((alias, state) in changes) packages.setComponentEnabledSetting(alias, state, flags)
    }
  }

  private val usual = ComponentName(context, "app.anx.numer.MainActivity")

  private fun aliases(): List<ComponentName> {
    val flags = PackageManager.GET_ACTIVITIES or PackageManager.MATCH_DISABLED_COMPONENTS
    val activities = packages.getPackageInfo(context.packageName, flags).activities.orEmpty()
    return activities.filter { it.targetActivity == AppActivity::class.java.name }
      .map { ComponentName(context, it.name) }
  }

  private fun isOn(alias: ComponentName): Boolean =
    when (packages.getComponentEnabledSetting(alias)) {
      PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> alias == usual
      PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
      else -> false
    }
}

internal fun <T> iconChanges(enabled: List<T>, wanted: T): List<Pair<T, Int>> = buildList {
  // older phones apply one change at a time and must never lose their last icon
  if (wanted !in enabled) add(wanted to PackageManager.COMPONENT_ENABLED_STATE_ENABLED)
  for (alias in enabled) {
    if (alias != wanted) add(alias to PackageManager.COMPONENT_ENABLED_STATE_DISABLED)
  }
}
