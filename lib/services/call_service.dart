import 'package:flutter/services.dart';

/// Communicates with native Android/iOS code for call detection,
/// foreground service, overlay management, and InCallService control.
class CallService {
  static const _channel = MethodChannel('com.smartcallmaster.app/calls');
  static const _eventChannel = EventChannel('com.smartcallmaster.app/call_events');

  /// Called when an incoming call is detected
  static Function(String number, String? name, String? photoUri)? onIncomingCall;

  /// Called when an outgoing call is detected
  static Function(String number, String? name, String? photoUri)? onOutgoingCall;

  /// Called when a call becomes active (answered)
  static Function(String? number)? onCallActive;

  /// Called when any call ends
  static Function()? onCallEnded;

  /// Called when the TTS engine should be warmed up
  static Function()? onWarmup;

  static Future<void> init() async {
    _eventChannel.receiveBroadcastStream().listen((event) {
      final data = Map<String, dynamic>.from(event as Map);
      final type = data['type'] as String;

      switch (type) {
        case 'incoming':
          onIncomingCall?.call(
            data['number'] as String? ?? 'Unknown',
            data['name'] as String?,
            data['photoUri'] as String?,
          );
          break;
        case 'outgoing':
          onOutgoingCall?.call(
            data['number'] as String? ?? 'Unknown',
            data['name'] as String?,
            data['photoUri'] as String?,
          );
          break;
        case 'active':
          onCallActive?.call(data['number'] as String?);
          break;
        case 'ended':
          onCallEnded?.call();
          break;
        case 'warmup':
          onWarmup?.call();
          break;
      }
    });
  }

  // ── Service control ─────────────────────────────────────────────────

  static Future<void> startService() async {
    try {
      await _channel.invokeMethod('startCallService');
    } on PlatformException catch (_) {}
  }

  static Future<void> stopService() async {
    try {
      await _channel.invokeMethod('stopCallService');
    } on PlatformException catch (_) {}
  }

  // ── Permissions ─────────────────────────────────────────────────────

  static Future<bool> checkOverlayPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkOverlayPermission');
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } on PlatformException catch (_) {}
  }

  static Future<void> requestBatteryOptimization() async {
    try {
      await _channel.invokeMethod('requestBatteryOptimization');
    } on PlatformException catch (_) {}
  }

  // ── Default Dialer ──────────────────────────────────────────────────

  static Future<bool> requestDefaultDialer() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestDefaultDialer');
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<bool> checkDefaultDialer() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkDefaultDialer');
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  // ── Call control (InCallService) ────────────────────────────────────

  static Future<void> answerCall() async {
    try {
      await _channel.invokeMethod('answerCall');
    } on PlatformException catch (_) {}
  }

  static Future<void> rejectCall() async {
    try {
      await _channel.invokeMethod('rejectCall');
    } on PlatformException catch (_) {}
  }

  static Future<void> endCall() async {
    try {
      await _channel.invokeMethod('endCall');
    } on PlatformException catch (_) {}
  }

  static Future<void> toggleMute() async {
    try {
      await _channel.invokeMethod('toggleMute');
    } on PlatformException catch (_) {}
  }

  static Future<void> toggleSpeaker() async {
    try {
      await _channel.invokeMethod('toggleSpeaker');
    } on PlatformException catch (_) {}
  }

  static Future<void> holdCall() async {
    try {
      await _channel.invokeMethod('holdCall');
    } on PlatformException catch (_) {}
  }

  static Future<void> sendDtmf(String digit) async {
    try {
      await _channel.invokeMethod('sendDtmf', {'digit': digit});
    } on PlatformException catch (_) {}
  }
}
