import 'package:flutter/services.dart';

/// Communicates with native Android/iOS code for call detection,
/// foreground service, and overlay management.
class CallService {
  static const _channel = MethodChannel('com.smartcallmaster.app/calls');
  static const _eventChannel = EventChannel('com.smartcallmaster.app/call_events');

  /// Called when an incoming call is detected
  static Function(String number, String? name, String? photoUri)? onIncomingCall;

  /// Called when an outgoing call is detected
  static Function(String number, String? name, String? photoUri)? onOutgoingCall;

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
        case 'ended':
          onCallEnded?.call();
          break;
        case 'warmup':
          onWarmup?.call();
          break;
      }
    });
  }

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
}
