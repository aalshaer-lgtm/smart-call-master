import 'package:flutter/services.dart';

/// Communicates with native Android/iOS code for call detection,
/// foreground service, and overlay management.
class CallService {
  static const _channel = MethodChannel('com.smartcallmaster.app/calls');
  static const _eventChannel = EventChannel('com.smartcallmaster.app/call_events');

  static Function(String number, String? name, String? photoUri)? onIncomingCall;
  static Function()? onCallEnded;

  static Future<void> init() async {
    _eventChannel.receiveBroadcastStream().listen((event) {
      final data = Map<String, dynamic>.from(event as Map);
      final type = data['type'] as String;

      if (type == 'incoming') {
        onIncomingCall?.call(
          data['number'] as String? ?? 'Unknown',
          data['name'] as String?,
          data['photoUri'] as String?,
        );
      } else if (type == 'ended') {
        onCallEnded?.call();
      }
    });
  }

  static Future<void> startService() async {
    try {
      await _channel.invokeMethod('startCallService');
    } on PlatformException catch (_) {
      // Service may not be available on all platforms
    }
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
