package app.anx.numer

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// the icon in the launcher, each colour is an alias in the manifest and one of them is on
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

  // the new one comes first, without any icon the launcher would drop the app
  private fun wear(name: String) {
    val all = aliases()
    val wanted = all.firstOrNull { it.className.endsWith(".$name") } ?: usual
    if (!isOn(wanted)) switch(wanted, true)
    all.filter { it != wanted && isOn(it) }.forEach { switch(it, false) }
  }

  private val usual = ComponentName(context, "app.anx.numer.MainActivity")

  private fun aliases(): List<ComponentName> {
    val flags = PackageManager.GET_ACTIVITIES or PackageManager.MATCH_DISABLED_COMPONENTS
    val activities = packages.getPackageInfo(context.packageName, flags).activities.orEmpty()
    return activities.filter { it.targetActivity != null }
      .map { ComponentName(context, it.name) }
  }

  private fun isOn(alias: ComponentName): Boolean =
    when (packages.getComponentEnabledSetting(alias)) {
      PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> alias == usual
      PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
      else -> false
    }

  private fun switch(alias: ComponentName, isOn: Boolean) {
    val state = if (isOn) {
      PackageManager.COMPONENT_ENABLED_STATE_ENABLED
    } else {
      PackageManager.COMPONENT_ENABLED_STATE_DISABLED
    }
    packages.setComponentEnabledSetting(alias, state, PackageManager.DONT_KILL_APP)
  }
}
