package com.livestockguard.feed

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/**
 * Low feed alerts and the Listen button. It does not depend on the name of the
 * app or on its MainActivity. One line in configureFlutterEngine turns it on:
 *
 *     flutterEngine.plugins.add(com.livestockguard.feed.FeedPlugin())
 */
class FeedPlugin : FlutterPlugin, ActivityAware, PluginRegistry.NewIntentListener {
    private var alarms: MethodChannel? = null
    private var voice: MethodChannel? = null
    private var device: Device? = null
    private var activity: Activity? = null
    private var link: ActivityPluginBinding? = null
    private var openedFrom: String? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val d = Device(binding.applicationContext)
        device = d
        voice = MethodChannel(binding.binaryMessenger, "livestockguard/device").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "speak") {
                    d.speak(call.argument<String>("text") ?: "", call.argument<String>("lang") ?: "en") { result.success(it) }
                } else {
                    result.notImplemented()
                }
            }
        }
        alarms = MethodChannel(binding.binaryMessenger, "livestockguard/alarms").apply {
            setMethodCallHandler { call, result ->
                try {
                    onAlarmCall(binding, call, result)
                } catch (e: Exception) {
                    result.error("alarms", e.message, null)
                }
            }
        }
    }

    private fun onAlarmCall(binding: FlutterPlugin.FlutterPluginBinding, call: MethodCall, result: MethodChannel.Result) {
        val context = binding.applicationContext
        when (call.method) {
            "sync" -> {
                Alarms.sync(context, call.arguments as String)
                result.success(null)
            }
            "status" -> result.success(
                mapOf("allowed" to Alarms.allowed(context), "maker" to Build.MANUFACTURER.lowercase())
            )
            "ask" -> {
                activity?.let { ask(it) }
                result.success(null)
            }
            "settings" -> {
                activity?.let { openSettings(it) }
                result.success(null)
            }
            "test" -> {
                Alarms.test(context, 10)
                result.success(null)
            }
            "takeOpened" -> {
                result.success(openedFrom)
                openedFrom = null
            }
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        alarms?.setMethodCallHandler(null)
        voice?.setMethodCallHandler(null)
        device?.close()
        alarms = null
        voice = null
        device = null
    }

    // ---------- The screen of the app ----------

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        link = binding
        activity = binding.activity
        binding.addOnNewIntentListener(this)
        take(binding.activity.intent)
    }

    override fun onDetachedFromActivity() {
        link?.removeOnNewIntentListener(this)
        link = null
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)
    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onNewIntent(intent: Intent): Boolean = take(intent)

    /** Remembers once that an alert opened the app. */
    private fun take(intent: Intent?): Boolean {
        val id = intent?.getStringExtra(Alarms.EXTRA_ID) ?: return false
        intent.removeExtra(Alarms.EXTRA_ID)
        openedFrom = id
        return true
    }

    private fun ask(screen: Activity) {
        val permission = Manifest.permission.POST_NOTIFICATIONS
        val prefs = screen.getSharedPreferences(Alarms.PREFS, Activity.MODE_PRIVATE)
        // Android stops showing its question after two refusals: open settings then.
        val canAsk = Build.VERSION.SDK_INT >= 33 &&
            (!prefs.getBoolean("asked", false) || screen.shouldShowRequestPermissionRationale(permission))
        if (canAsk) {
            prefs.edit().putBoolean("asked", true).apply()
            screen.requestPermissions(arrayOf(permission), 7171)
        } else {
            openSettings(screen)
        }
    }

    private fun openSettings(screen: Activity) {
        screen.startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", screen.packageName, null))
        )
    }
}
