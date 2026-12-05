package uz.lumi.mobileapp

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The app's only Flutter activity. It is launched through one of the
 * launcher aliases in the manifest (".MainActivity" = usual icon,
 * ".NewYearIcon"), which is how the home screen icon can change: see
 * [AppIconSwitcher].
 */
class LumiActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AppIconSwitcher.CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setIcon" -> {
                        AppIconSwitcher.request(this, call.argument<String>("icon"))
                        result.success(null)
                    }
                    "getIcon" -> result.success(AppIconSwitcher.target(this))
                    else -> result.notImplemented()
                }
            }
    }

    // The icon is swapped only once the user has left the app: enabling and
    // disabling launcher components can make some launchers (and Android 9
    // and older) close the app, which must not happen mid-booking.
    override fun onStop() {
        super.onStop()
        AppIconSwitcher.applyPending(this)
    }
}
