package app.anx.numer

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// leads to the page of the phone where notifications of the app are allowed
class PhoneSettings(private val activity: Activity, messenger: BinaryMessenger) {
  private val channel = MethodChannel(messenger, "numer/phone_settings")

  init {
    channel.setMethodCallHandler { call, result ->
      if (call.method == "notifications") {
        result.success(open(notifications()))
      } else {
        result.notImplemented()
      }
    }
  }

  fun release() = channel.setMethodCallHandler(null)

  private fun notifications(): Intent =
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
      Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
        .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
    } else {
      Intent(
        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
        Uri.fromParts("package", activity.packageName, null)
      )
    }

  private fun open(intent: Intent): Boolean =
    try {
      activity.startActivity(intent)
      true
    } catch (_: ActivityNotFoundException) {
      false
    }
}
