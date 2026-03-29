package com.example.gatekeeper

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.view.accessibility.AccessibilityEvent
import org.json.JSONArray
import android.content.BroadcastReceiver
import android.content.IntentFilter

class GateKeeperService : AccessibilityService() {

    private val allowedAppsTimestamps = mutableMapOf<String, Long>()
    private var lastPackageName: String? = null
    private val SESSION_TIMEOUT = 15 * 60 * 1000L // 15 minutes
    
    private val allowAppReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == "com.example.gatekeeper.ALLOW_APP") {
                val pkg = intent.getStringExtra("packageName")
                if (pkg != null) {
                    allowedAppsTimestamps[pkg] = System.currentTimeMillis()
                    val launchIntent = packageManager.getLaunchIntentForPackage(pkg)
                    if (launchIntent != null) {
                        launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                        startActivity(launchIntent)
                    }
                }
            }
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        val filter = IntentFilter("com.example.gatekeeper.ALLOW_APP")
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(allowAppReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(allowAppReceiver, filter)
        }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            val packageName = event.packageName?.toString() ?: return
            
            // 1. Skip internal activity transitions (Activity A -> Activity B in same app)
            if (packageName == lastPackageName) return
            lastPackageName = packageName
            
            // 2. Ignore system UI/Launcher
            if (packageName == "com.example.gatekeeper" || 
                packageName.contains("launcher") || 
                packageName.contains("home") ||
                packageName == "android" ||
                packageName == "com.android.systemui") {
                return
            }
            
            // 3. Check session-based allowance
            val lastAllowed = allowedAppsTimestamps[packageName] ?: 0L
            val now = System.currentTimeMillis()
            if (now - lastAllowed < SESSION_TIMEOUT) {
                return
            }
            
            // 4. Trigger Interstitial if guarded
            val isGuarded = checkIsGuarded(packageName)
            if (isGuarded) {
                launchInterstitial(packageName)
            }
        }
    }

    private fun checkIsGuarded(packageName: String): Boolean {
        try {
            val prefs: SharedPreferences = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val jsonStr = prefs.getString("flutter.guarded_apps", null) ?: return false
            val array = JSONArray(jsonStr)
            for (i in 0 until array.length()) {
                if (array.getString(i) == packageName) return true
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        return false
    }

    private fun launchInterstitial(packageName: String) {
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("LAUNCHED_PACKAGE", packageName)
        }
        startActivity(intent)
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        super.onDestroy()
        unregisterReceiver(allowAppReceiver)
    }
}