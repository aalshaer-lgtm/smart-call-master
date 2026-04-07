import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/translations.dart';
import '../services/call_service.dart';
import '../services/tts_service.dart';

enum CallType { incoming, outgoing }
enum CallState { idle, ringing, dialing, active }

class AppProvider extends ChangeNotifier {
  String _language = 'en';
  bool _serviceEnabled = false;
  bool _permissionsGranted = false;
  double _voicePitch = 1.0;
  double _speechRate = 0.5;
  double _fontSize = 55.0;
  String _imageMode = 'circle';
  double _circleSize = 130.0;

  // Default dialer state
  bool _isDefaultDialer = false;

  // Call overlay state
  bool _showCallOverlay = false;
  String? _callerName;
  String _callerNumber = '';
  String? _callerPhotoUri;
  CallType _callType = CallType.incoming;
  CallState _callState = CallState.idle;

  // In-call controls state
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isOnHold = false;

  String get language => _language;
  bool get serviceEnabled => _serviceEnabled;
  bool get permissionsGranted => _permissionsGranted;
  double get voicePitch => _voicePitch;
  double get speechRate => _speechRate;
  double get fontSize => _fontSize;
  String get imageMode => _imageMode;
  double get circleSize => _circleSize;
  bool get isDefaultDialer => _isDefaultDialer;
  bool get showCallOverlay => _showCallOverlay;
  String? get callerName => _callerName;
  String get callerNumber => _callerNumber;
  String? get callerPhotoUri => _callerPhotoUri;
  CallType get callType => _callType;
  CallState get callState => _callState;
  bool get isMuted => _isMuted;
  bool get isSpeakerOn => _isSpeakerOn;
  bool get isOnHold => _isOnHold;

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

    // Check default dialer status
    _isDefaultDialer = await CallService.checkDefaultDialer();

    // Set up native call listeners for both directions
    CallService.onIncomingCall = _handleIncomingCall;
    CallService.onOutgoingCall = _handleOutgoingCall;
    CallService.onCallActive = _handleCallActive;
    CallService.onCallEnded = _handleCallEnded;
    CallService.onWarmup = _handleWarmup;
    await CallService.init();

    if (_serviceEnabled && _permissionsGranted) {
      await CallService.startService();
    }

    notifyListeners();
  }

  void _handleWarmup() {
    TtsService().warmUp();
  }

  void _handleIncomingCall(String number, String? name, String? photoUri) {
    _callerNumber = number;
    _callerName = name;
    _callerPhotoUri = photoUri;
    _callType = CallType.incoming;
    _callState = CallState.ringing;
    _showCallOverlay = true;
    _isMuted = false;
    _isSpeakerOn = false;
    _isOnHold = false;
    notifyListeners();

    TtsService().announceIncomingCall(callerName: name, callerNumber: number);
  }

  void _handleOutgoingCall(String number, String? name, String? photoUri) {
    _callerNumber = number;
    _callerName = name;
    _callerPhotoUri = photoUri;
    _callType = CallType.outgoing;
    _callState = CallState.dialing;
    _showCallOverlay = true;
    _isMuted = false;
    _isSpeakerOn = false;
    _isOnHold = false;
    notifyListeners();

    TtsService().announceOutgoingCall(callerName: name, callerNumber: number);
  }

  void _handleCallActive(String? number) {
    _callState = CallState.active;
    TtsService().stop(); // Stop TTS when call is answered
    notifyListeners();
  }

  void _handleCallEnded() {
    _callState = CallState.idle;
    _showCallOverlay = false;
    _callerName = null;
    _callerNumber = '';
    _callerPhotoUri = null;
    _isMuted = false;
    _isSpeakerOn = false;
    _isOnHold = false;
    TtsService().stop();
    notifyListeners();
  }

  void dismissCallOverlay() {
    _showCallOverlay = false;
    _callerName = null;
    _callerNumber = '';
    _callerPhotoUri = null;
    _callState = CallState.idle;
    _isMuted = false;
    _isSpeakerOn = false;
    _isOnHold = false;
    TtsService().stop();
    notifyListeners();
  }

  // ── Call controls (InCallService) ──────────────────────────────────

  Future<void> answerCall() async {
    await CallService.answerCall();
    _callState = CallState.active;
    TtsService().stop();
    notifyListeners();
  }

  Future<void> rejectCall() async {
    await CallService.rejectCall();
    dismissCallOverlay();
  }

  Future<void> endCall() async {
    await CallService.endCall();
    // Will be cleaned up by onCallEnded event
  }

  Future<void> toggleMute() async {
    await CallService.toggleMute();
    _isMuted = !_isMuted;
    notifyListeners();
  }

  Future<void> toggleSpeaker() async {
    await CallService.toggleSpeaker();
    _isSpeakerOn = !_isSpeakerOn;
    notifyListeners();
  }

  Future<void> toggleHold() async {
    await CallService.holdCall();
    _isOnHold = !_isOnHold;
    notifyListeners();
  }

  Future<void> sendDtmf(String digit) async {
    await CallService.sendDtmf(digit);
  }

  // ── Default Dialer ────────────────────────────────────────────────

  Future<bool> requestDefaultDialer() async {
    final result = await CallService.requestDefaultDialer();
    _isDefaultDialer = result;
    notifyListeners();
    return result;
  }

  Future<void> refreshDefaultDialerStatus() async {
    _isDefaultDialer = await CallService.checkDefaultDialer();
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
