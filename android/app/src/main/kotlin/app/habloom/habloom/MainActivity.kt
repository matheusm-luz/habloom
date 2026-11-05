package app.habloom.habloom

import android.Manifest
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Tells a notification permission that can still be requested from one
        // that only the system settings can grant (spec 006), and whether the
        // OS has a runtime permission at all (spec 008). The plugin has no call
        // for either.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canAskAgain" -> result.success(canAskAgain())
                    "hasRuntimePermission" ->
                        result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)
                    else -> result.notImplemented()
                }
            }
    }

    // Android 12 and below have no runtime notification permission: a
    // notification turned off can only be turned on in the settings.
    private fun canAskAgain(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)

    private companion object {
        const val CHANNEL = "app.habloom/notifications"
    }
}
