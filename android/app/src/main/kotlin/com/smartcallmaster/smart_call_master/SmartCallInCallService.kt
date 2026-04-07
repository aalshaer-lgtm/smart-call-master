package com.smartcallmaster.smart_call_master

import android.os.Build
import android.telecom.Call
import android.telecom.CallAudioState
import android.telecom.InCallService
import android.database.Cursor
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.ContactsContract
import android.util.Log

/**
 * InCallService — The system binds to this when we are the Default Dialer.
 * This replaces the native phone UI. All incoming/outgoing calls flow through here.
 */
class SmartCallInCallService : InCallService() {

    companion object {
        private const val TAG = "SmartCallInCall"
        var instance: SmartCallInCallService? = null
        var currentCall: Call? = null
    }

    private val handler = Handler(Looper.getMainLooper())

    private val callCallback = object : Call.Callback() {
        override fun onStateChanged(call: Call, state: Int) {
            super.onStateChanged(call, state)
            Log.d(TAG, "Call state changed: $state")

            when (state) {
                Call.STATE_RINGING -> {
                    val number = getCallNumber(call)
                    val contact = lookupContact(number)
                    sendCallEvent("incoming", number, contact?.first, contact?.second)
                }
                Call.STATE_DIALING, Call.STATE_CONNECTING -> {
                    val number = getCallNumber(call)
                    val contact = lookupContact(number)
                    sendCallEvent("outgoing", number, contact?.first, contact?.second)
                }
                Call.STATE_ACTIVE -> {
                    sendCallEvent("active", getCallNumber(call), null, null)
                }
                Call.STATE_DISCONNECTED -> {
                    sendCallEvent("ended", null, null, null)
                    currentCall?.unregisterCallback(this)
                    currentCall = null
                }
            }
        }
    }

    override fun onCallAdded(call: Call) {
        super.onCallAdded(call)
        Log.d(TAG, "onCallAdded: ${call.state}")
        currentCall = call
        instance = this
        call.registerCallback(callCallback)

        // Send initial state immediately
        val number = getCallNumber(call)
        val contact = lookupContact(number)

        when (call.state) {
            Call.STATE_RINGING -> {
                sendCallEvent("incoming", number, contact?.first, contact?.second)
            }
            Call.STATE_DIALING, Call.STATE_CONNECTING -> {
                sendCallEvent("outgoing", number, contact?.first, contact?.second)
            }
        }
    }

    override fun onCallRemoved(call: Call) {
        super.onCallRemoved(call)
        Log.d(TAG, "onCallRemoved")
        call.unregisterCallback(callCallback)
        sendCallEvent("ended", null, null, null)
        currentCall = null
        if (instance == this) instance = null
    }

    // ── Call control methods (called from Flutter via MethodChannel) ────

    fun answerCall() {
        currentCall?.answer(android.telecom.VideoProfile.STATE_AUDIO_ONLY)
    }

    fun rejectCall() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            currentCall?.reject(Call.REJECT_REASON_DECLINED)
        } else {
            @Suppress("DEPRECATION")
            currentCall?.reject(false, null)
        }
    }

    fun endCall() {
        currentCall?.disconnect()
    }

    fun toggleMute() {
        val audioState = callAudioState
        setMuted(!audioState.isMuted)
    }

    fun toggleSpeaker() {
        val audioState = callAudioState
        if (audioState.route == CallAudioState.ROUTE_SPEAKER) {
            setAudioRoute(CallAudioState.ROUTE_EARPIECE)
        } else {
            setAudioRoute(CallAudioState.ROUTE_SPEAKER)
        }
    }

    fun holdCall() {
        val call = currentCall ?: return
        if (call.state == Call.STATE_HOLDING) {
            call.unhold()
        } else {
            call.hold()
        }
    }

    fun sendDtmf(digit: Char) {
        currentCall?.playDtmfTone(digit)
        currentCall?.stopDtmfTone()
    }

    // ── Helpers ─────────────────────────────────────────────────────────

    private fun getCallNumber(call: Call): String {
        return call.details?.handle?.schemeSpecificPart ?: "Unknown"
    }

    private fun sendCallEvent(type: String, number: String?, name: String?, photoUri: String?) {
        val data = hashMapOf<String, Any?>(
            "type" to type,
            "number" to number,
            "name" to name,
            "photoUri" to photoUri
        )
        handler.post {
            MainActivity.eventSink?.success(data)
        }
    }

    private fun lookupContact(phoneNumber: String): Pair<String, String?>? {
        if (phoneNumber == "Unknown" || phoneNumber.isBlank()) return null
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
                    val photo = it.getString(1)
                    return Pair(name, photo)
                }
            }
        } catch (_: Exception) {}
        return null
    }
}
