import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/translations.dart';
import '../services/call_service.dart';
import '../services/tts_service.dart';

enum CallType { incoming, outgoing }

class AppProvider extends ChangeNotifier {
  String _language = 'en';
  bool _serviceEnabled = false;
  bool _permissionsGranted = false;
  double _voicePitch = 1.0;
  double _speechRate = 0.5;
  double _fontSize = 55.0;
  String _imageMode = 'circle';
  double _circleSize = 130.0;

  // Call overlay state
  bool _showCallOverlay = false;
  String? _callerName;
  String _callerNumber = '';
  String? _callerPhotoUri;
  CallType _callType = CallType.incoming;

  String get language => _language;
  bool get serviceEnabled => _serviceEnabled;
  bool get permissionsGranted => _permissionsGranted;
  double get voicePitch => _voicePitch;
  double get speechRate => _speechRate;
  double get fontSize => _fontSize;
  String get imageMode => _imageMode;
  double get circleSize => _circleSize;
  bool get showCallOverlay => _showCallOverlay;
  String? get callerName => _callerName;
  String get callerNumber => _callerNumber;
  String? get callerPhotoUri => _callerPhotoUri;
  CallType get callType => _callType;

  String t(String key) {
    return translations[_language]?[key] ?? translations['en']?[key] ?? key;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString('language') ?? 'en';
    _serviceEnabled = prefs.getBool('serviceEnabled') ?? false;
    _permissionsGranted = prefs.getBool('permissionsGranted') ?? false;
    _voicePitch = prefs.getDouble('voicePitch') ?? 1.0;
    _speechRate = prefs.getDouble('speechRate') ?? 0.5;
    _fontSize = prefs.getDouble('fontSize') ?? 55.0;
    _imageMode = prefs.getString('imageMode') ?? 'circle';
    _circleSize = prefs.getDouble('circleSize') ?? 130.0;

    await TtsService().init();

    // Set up native call listeners for both directions
    CallService.onIncomingCall = _handleIncomingCall;
    CallService.onOutgoingCall = _handleOutgoingCall;
    CallService.onCallEnded = _handleCallEnded;
    CallService.onWarmup = _handleWarmup;
    await CallService.init();

    if (_serviceEnabled && _permissionsGranted) {
      await CallService.startService();
    }

    notifyListeners();
  }

  void _handleWarmup() {
    // Warm up TTS engine so it's ready instantly
    TtsService().warmUp();
  }

  void _handleIncomingCall(String number, String? name, String? photoUri) {
    _callerNumber = number;
    _callerName = name;
    _callerPhotoUri = photoUri;
    _callType = CallType.incoming;
    _showCallOverlay = true;
    notifyListeners();

    TtsService().announceIncomingCall(callerName: name, callerNumber: number);
  }

  void _handleOutgoingCall(String number, String? name, String? photoUri) {
    _callerNumber = number;
    _callerName = name;
    _callerPhotoUri = photoUri;
    _callType = CallType.outgoing;
    _showCallOverlay = true;
    notifyListeners();

    TtsService().announceOutgoingCall(callerName: name, callerNumber: number);

    // Auto-dismiss outgoing overlay after 6 seconds (dialing starts quickly)
    Future.delayed(const Duration(seconds: 6), () {
      if (_showCallOverlay && _callType == CallType.outgoing) {
        dismissCallOverlay();
      }
    });
  }

  void _handleCallEnded() {
    dismissCallOverlay();
  }

  void dismissCallOverlay() {
    _showCallOverlay = false;
    _callerName = null;
    _callerNumber = '';
    _callerPhotoUri = null;
    TtsService().stop();
    notifyListeners();
  }

  /// Simulate a call for testing (supports both directions)
  void simulateCall({
    required String name,
    required String number,
    String? photoUri,
    CallType type = CallType.incoming,
  }) {
    if (type == CallType.incoming) {
      _handleIncomingCall(number, name, photoUri);
    } else {
      _handleOutgoingCall(number, name, photoUri);
    }

    Future.delayed(const Duration(seconds: 8), () {
      if (_showCallOverlay) dismissCallOverlay();
    });
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    notifyListeners();
  }

  Future<void> setServiceEnabled(bool enabled) async {
    _serviceEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('serviceEnabled', enabled);

    if (enabled && _permissionsGranted) {
      await CallService.startService();
    } else {
      await CallService.stopService();
    }

    notifyListeners();
  }

  Future<void> setPermissionsGranted(bool granted) async {
    _permissionsGranted = granted;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('permissionsGranted', granted);
    notifyListeners();
  }

  Future<void> setVoicePitch(double value) async {
    _voicePitch = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('voicePitch', value);
    notifyListeners();
  }

  Future<void> setSpeechRate(double value) async {
    _speechRate = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('speechRate', value);
    notifyListeners();
  }

  Future<void> setFontSize(double value) async {
    _fontSize = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', value);
    notifyListeners();
  }

  Future<void> setImageMode(String mode) async {
    _imageMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('imageMode', mode);
    notifyListeners();
  }

  Future<void> setCircleSize(double value) async {
    _circleSize = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('circleSize', value);
    notifyListeners();
  }
}
