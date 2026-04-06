import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _warmedUp = false;
  Timer? _keepAliveTimer;

  /// Detect if text contains Arabic characters
  static bool isArabic(String text) {
    return RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]').hasMatch(text);
  }

  /// Detect if text is only digits (phone number)
  static bool isPhoneNumber(String text) {
    return RegExp(r'^\+?[\d\s\-()]+$').hasMatch(text.trim());
  }

  Future<void> init() async {
    if (_initialized) return;

    // Enable shared instance so TTS works alongside ringtone/dialer tone
    await _tts.setSharedInstance(true);

    // Configure audio session for ducking — lowers ringtone/dialer volume while speaking
    await _tts.setIosAudioCategory(
      IosTextToSpeechAudioCategory.playback,
      [
        IosTextToSpeechAudioCategoryOptions.allowBluetooth,
        IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
        IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        IosTextToSpeechAudioCategoryOptions.duckOthers,
      ],
    );

    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);

    _initialized = true;

    // Start keep-alive warm-up cycle
    _startKeepAlive();
  }

  /// Keep-alive: periodically re-initializes the TTS engine so it's ready
  /// to speak instantly when a call state changes (no cold-start delay).
  void _startKeepAlive() {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
      await warmUp();
    });
    // Immediate first warm-up
    warmUp();
  }

  /// Warm up the TTS engine by setting language and speaking silence.
  /// This ensures the engine is loaded in memory and ready to speak instantly.
  Future<void> warmUp() async {
    if (!_initialized) await init();
    if (_warmedUp) return;

    try {
      // Set both locales to preload voice data
      await _tts.setLanguage('en-US');
      await _tts.setLanguage('ar');
      // Speak empty string to force engine load without audible output
      await _tts.setSilence(100);
      _warmedUp = true;
    } catch (_) {}
  }

  /// Announce an INCOMING call
  Future<void> announceIncomingCall({
    required String? callerName,
    required String callerNumber,
  }) async {
    await _announceCall(
      callerName: callerName,
      callerNumber: callerNumber,
      direction: CallDirection.incoming,
    );
  }

  /// Announce an OUTGOING call
  Future<void> announceOutgoingCall({
    required String? callerName,
    required String callerNumber,
  }) async {
    await _announceCall(
      callerName: callerName,
      callerNumber: callerNumber,
      direction: CallDirection.outgoing,
    );
  }

  Future<void> _announceCall({
    required String? callerName,
    required String callerNumber,
    required CallDirection direction,
  }) async {
    await init();

    final prefs = await SharedPreferences.getInstance();
    final pitch = prefs.getDouble('voicePitch') ?? 1.0;
    final rate = prefs.getDouble('speechRate') ?? 0.5;

    await _tts.setPitch(pitch);
    await _tts.setSpeechRate(rate);

    String textToSpeak;
    String locale;

    if (callerName != null && callerName.isNotEmpty && !isPhoneNumber(callerName)) {
      if (isArabic(callerName)) {
        locale = 'ar';
        textToSpeak = direction == CallDirection.incoming
            ? 'مكالمة واردة من $callerName'
            : 'جاري الاتصال بـ $callerName';
      } else {
        locale = 'en-US';
        textToSpeak = direction == CallDirection.incoming
            ? 'Incoming call from $callerName'
            : 'Calling $callerName';
      }
    } else {
      // No name — announce digits one by one
      locale = 'en-US';
      final digits = callerNumber.replaceAll(RegExp(r'[^\d]'), '');
      final spaced = digits.split('').join(', ');
      textToSpeak = direction == CallDirection.incoming
          ? 'Incoming call from number: $spaced'
          : 'Calling number: $spaced';
    }

    await _tts.setLanguage(locale);
    await _tts.speak(textToSpeak);
  }

  Future<void> testVoice({
    required String language,
    required double pitch,
    required double rate,
  }) async {
    await init();
    await _tts.setPitch(pitch);
    await _tts.setSpeechRate(rate);

    if (language == 'ar') {
      await _tts.setLanguage('ar');
      await _tts.speak('مكالمة واردة من أحمد حسن. جاري الاتصال بـ سارة جونسون.');
    } else {
      await _tts.setLanguage('en-US');
      await _tts.speak('Incoming call from Ahmed Hassan. Calling Sarah Johnson.');
    }
  }

  Future<void> stop() async {
    await _tts.stop();
  }

  void dispose() {
    _keepAliveTimer?.cancel();
    _tts.stop();
  }
}

enum CallDirection { incoming, outgoing }
