package com.smartcallmaster.smart_call_master

import android.app.*
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.database.Cursor
import android.net.Uri
import android.os.Build
import android.os.IBinder
import android.provider.ContactsContract
import android.telephony.TelephonyManager
import androidx.core.app.NotificationCompat

class CallListenerService : Service() {

    companion object {
        const val CHANNEL_ID = "smart_call_master_service"
        const val NOTIFICATION_ID = 1001
    }

    private var callReceiver: BroadcastReceiver? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        startForeground(NOTIFICATION_ID, buildNotification())
        registerCallReceiver()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        callReceiver?.let {
            try { unregisterReceiver(it) } catch (_: Exception) {}
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Call Listener Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Listening for incoming calls"
                setShowBadge(false)
            }
            val nm = getSystemService(NotificationManager::class.java)
            nm.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(): Notification {
        val pendingIntent = PendingIntent.getActivity(
            this, 0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Smart Call Master")
            .setContentText("Listening for incoming calls...")
            .setSmallIcon(android.R.drawable.ic_menu_call)
            .setOngoing(true)
            .setContentIntent(pendingIntent)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    private fun registerCallReceiver() {
        callReceiver = object : BroadcastReceiver() {
            private var lastState = TelephonyManager.CALL_STATE_IDLE

            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action != TelephonyManager.ACTION_PHONE_STATE_CHANGED) return

                val state = intent.getStringExtra(TelephonyManager.EXTRA_STATE) ?: return
                val number = intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER)

                when (state) {
                    TelephonyManager.EXTRA_STATE_RINGING -> {
                        if (lastState == TelephonyManager.CALL_STATE_IDLE && number != null) {
                            lastState = TelephonyManager.CALL_STATE_RINGING
                            handleIncomingCall(number)
                        }
                    }
                    TelephonyManager.EXTRA_STATE_IDLE -> {
                        if (lastState == TelephonyManager.CALL_STATE_RINGING) {
                            lastState = TelephonyManager.CALL_STATE_IDLE
                            handleCallEnded()
                        }
                        lastState = TelephonyManager.CALL_STATE_IDLE
                    }
                    TelephonyManager.EXTRA_STATE_OFFHOOK -> {
                        lastState = TelephonyManager.CALL_STATE_OFFHOOK
                        handleCallEnded()
                    }
                }
            }
        }

        val filter = IntentFilter(TelephonyManager.ACTION_PHONE_STATE_CHANGED)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(callReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(callReceiver, filter)
        }
    }

    private fun handleIncomingCall(number: String) {
        val contactInfo = lookupContact(number)
        val data = hashMapOf<String, Any?>(
            "type" to "incoming",
            "number" to number,
            "name" to contactInfo?.first,
            "photoUri" to contactInfo?.second
        )

        // Send to Flutter via EventChannel
        MainActivity.eventSink?.success(data)
    }

    private fun handleCallEnded() {
        val data = hashMapOf<String, Any?>("type" to "ended")
        MainActivity.eventSink?.success(data)
    }

    private fun lookupContact(phoneNumber: String): Pair<String, String?>? {
        try {
            val uri = Uri.withAppendedPath(
                ContactsContract.PhoneLookup.CONTENT_FILTER_URI,
                Uri.encode(phoneNumber)
            )
            val cursor: Cursor? = contentResolver.query(
                uri,
                arrayOf(
                    ContactsContract.PhoneLookup.DISPLAY_NAME,
                    ContactsContract.PhoneLookup.PHOTO_URI
                ),
                null, null, null
            )
            cursor?.use {
                if (it.moveToFirst()) {
                    val name = it.getString(0)
                    val photoUri = it.getString(1)
                    return Pair(name, photoUri)
                }
            }
        } catch (_: Exception) {}
        return null
    }
}
