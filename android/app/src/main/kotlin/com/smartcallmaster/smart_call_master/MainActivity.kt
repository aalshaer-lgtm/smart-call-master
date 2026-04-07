package com.smartcallmaster.smart_call_master

import android.app.role.RoleManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.telecom.TelecomManager
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val METHOD_CHANNEL = "com.smartcallmaster.app/calls"
    private val EVENT_CHANNEL = "com.smartcallmaster.app/call_events"
    private val TAG = "SmartCallMain"

    companion object {
        var eventSink: EventChannel.EventSink? = null
        private const val REQUEST_DEFAULT_DIALER = 1001
        private var pendingDefaultDialerResult: MethodChannel.Result? = null
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Method channel for commands from Flutter
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startCallService" -> {
                        startCallListenerService()
                        result.success(null)
                    }
                    "stopCallService" -> {
                        stopCallListenerService()
                        result.success(null)
                    }
                    "checkOverlayPermission" -> {
                        result.success(checkOverlayPermission())
                    }
                    "requestOverlayPermission" -> {
                        requestOverlayPermission()
                        result.success(null)
                    }
                    "requestBatteryOptimization" -> {
                        requestBatteryOptimization()
                        result.success(null)
                    }

                    // ── Default Dialer ──────────────────────────────
                    "requestDefaultDialer" -> {
                        requestDefaultDialer(result)
                    }
                    "checkDefaultDialer" -> {
                        result.success(isDefaultDialer())
                    }

                    // ── Call control (forwarded to InCallService) ───
                    "answerCall" -> {
                        SmartCallInCallService.instance?.answerCall()
                        result.success(null)
                    }
                    "rejectCall" -> {
                        SmartCallInCallService.instance?.rejectCall()
                        result.success(null)
                    }
                    "endCall" -> {
                        SmartCallInCallService.instance?.endCall()
                        result.success(null)
                    }
                    "toggleMute" -> {
                        SmartCallInCallService.instance?.toggleMute()
                        result.success(null)
                    }
                    "toggleSpeaker" -> {
                        SmartCallInCallService.instance?.toggleSpeaker()
                        result.success(null)
                    }
                    "holdCall" -> {
                        SmartCallInCallService.instance?.holdCall()
                        result.success(null)
                    }
                    "sendDtmf" -> {
                        val digit = call.argument<String>("digit")
                        if (digit != null && digit.isNotEmpty()) {
                            SmartCallInCallService.instance?.sendDtmf(digit[0])
                        }
                        result.success(null)
                    }

                    else -> result.notImplemented()
                }
            }

        // Event channel for sending call events to Flutter
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }

    // ── Default Dialer ──────────────────────────────────────────────────

    private fun isDefaultDialer(): Boolean {
        val tm = getSystemService(TELECOM_SERVICE) as TelecomManager
        return packageName == tm.defaultDialerPackage
    }

    private fun requestDefaultDialer(result: MethodChannel.Result) {
        if (isDefaultDialer()) {
            result.success(true)
            return
        }

        pendingDefaultDialerResult = result

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // Android 10+ — use RoleManager
            val roleManager = getSystemService(ROLE_SERVICE) as RoleManager
            if (roleManager.isRoleAvailable(RoleManager.ROLE_DIALER)) {
                val intent = roleManager.createRequestRoleIntent(RoleManager.ROLE_DIALER)
                startActivityForResult(intent, REQUEST_DEFAULT_DIALER)
            } else {
                pendingDefaultDialerResult = null
                result.success(false)
            }
        } else {
            // Android 6-9 — use TelecomManager
            val intent = Intent(TelecomManager.ACTION_CHANGE_DEFAULT_DIALER)
            intent.putExtra(TelecomManager.EXTRA_CHANGE_DEFAULT_DIALER_PACKAGE_NAME, packageName)
            startActivityForResult(intent, REQUEST_DEFAULT_DIALER)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_DEFAULT_DIALER) {
            val isDefault = isDefaultDialer()
            Log.d(TAG, "Default dialer result: $isDefault")
            pendingDefaultDialerResult?.success(isDefault)
            pendingDefaultDialerResult = null
        }
    }

    // ── Service management ──────────────────────────────────────────────

    private fun startCallListenerService() {
        val intent = Intent(this, CallListenerService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun stopCallListenerService() {
        val intent = Intent(this, CallListenerService::class.java)
        stopService(intent)
    }

    // ── Permissions ─────────────────────────────────────────────────────

    private fun checkOverlayPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(this)
        } else {
            true
        }
    }

    private fun requestOverlayPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")
            )
            startActivity(intent)
        }
    }

    private fun requestBatteryOptimization() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val pm = getSystemService(POWER_SERVICE) as PowerManager
            if (!pm.isIgnoringBatteryOptimizations(packageName)) {
                val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
                intent.data = Uri.parse("package:$packageName")
                startActivity(intent)
            }
        }
    }
}
