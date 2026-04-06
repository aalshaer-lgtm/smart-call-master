import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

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

    // Enable shared instance so TTS works alongside ringtone
    await _tts.setSharedInstance(true);

    // Configure audio session for mixing/ducking with ringtone
    await _tts.setIosAudioCategory(
      IosTextToSpeechAudioCategory.ambient,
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
  }

  Future<void> announceCall({
    required String? callerName,
    required String callerNumber,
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
      // We have a contact name
      if (isArabic(callerName)) {
        locale = 'ar';
        textToSpeak = 'مكالمة واردة من $callerName';
      } else {
        locale = 'en-US';
        textToSpeak = 'Incoming call from $callerName';
      }
    } else {
      // No name — announce digits one by one
      locale = 'en-US';
      final digits = callerNumber.replaceAll(RegExp(r'[^\d]'), '');
      final spaced = digits.split('').join(', ');
      textToSpeak = 'Incoming call from number: $spaced';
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
      await _tts.speak('مكالمة واردة من أحمد حسن');
    } else {
      await _tts.setLanguage('en-US');
      await _tts.speak('Incoming call from Ahmed Hassan');
    }
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
