package uz.lumi.mobileapp

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.util.Log

/**
 * Switches the launcher icon between the launcher aliases declared in the
 * manifest. Flutter asks for an icon with [request]; it is applied in
 * [applyPending] when the activity stops, so the swap never happens while the
 * user is looking at the app.
 *
 * Exactly one alias is enabled at any time. Swapping can remove the icon from
 * the home screen on some launchers (the app stays in the app drawer); that
 * is how Android launcher aliases work and is why the swap should be rare.
 */
object AppIconSwitcher {
    const val CHANNEL = "lumi_pass/app_icon"

    private const val PREFS = "app_icon_switcher"
    private const val KEY_PENDING = "pending"

    /** Icon name sent from Flutter → alias class name. "default" first. */
    private val aliases = linkedMapOf(
        "default" to ".MainActivity",
        "new_year" to ".NewYearIcon",
    )

    private fun component(context: Context, alias: String) =
        ComponentName(context.packageName, "uz.lumi.mobileapp$alias")

    private fun isEnabled(context: Context, alias: String): Boolean {
        val pm = context.packageManager
        return when (pm.getComponentEnabledSetting(component(context, alias))) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED -> false
            // Not changed at runtime: the manifest's android:enabled decides,
            // which is true only for the default alias.
            else -> alias == aliases["default"]
        }
    }

    /** The icon shown now: "default" or "new_year". */
    fun current(context: Context): String =
        aliases.entries.firstOrNull { isEnabled(context, it.value) }?.key ?: "default"

    /**
     * The icon there will be once the app is left: the queued one if a
     * switch is waiting, else the one shown. Flutter compares against this,
     * so a newer request always replaces an older queued one.
     */
    fun target(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_PENDING, null) ?: current(context)

    /** Remembers the wanted icon; [applyPending] puts it in place. */
    fun request(context: Context, icon: String?) {
        val wanted = if (icon != null && aliases.containsKey(icon)) icon else "default"
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY_PENDING, wanted).apply()
    }

    fun applyPending(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val wanted = prefs.getString(KEY_PENDING, null) ?: return
        if (wanted == current(context)) {
            prefs.edit().remove(KEY_PENDING).apply()
            return
        }
        try {
            val pm = context.packageManager
            // Enable the new one first, so there is never a moment with no
            // launcher entry at all.
            pm.setComponentEnabledSetting(
                component(context, aliases.getValue(wanted)),
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                PackageManager.DONT_KILL_APP,
            )
            for ((name, alias) in aliases) {
                if (name == wanted) continue
                pm.setComponentEnabledSetting(
                    component(context, alias),
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                    PackageManager.DONT_KILL_APP,
                )
            }
            prefs.edit().remove(KEY_PENDING).apply()
        } catch (e: Exception) {
            Log.w("AppIconSwitcher", "icon switch to $wanted failed", e)
        }
    }
}
