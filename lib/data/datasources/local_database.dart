import 'package:shared_preferences/shared_preferences.dart';

class LocalDatabase {
  static const String _geminiApiKey = 'gemini_api_key';
  static const String _mockModeKey = 'mock_firebase_mode';
  static const String _userSessionEmail = 'user_session_email';

  // Singleton instance
  static final LocalDatabase instance = LocalDatabase._internal();
  LocalDatabase._internal();

  SharedPreferences? _prefs;

  // Initialize preferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Save Gemini API Key
  Future<bool> saveGeminiKey(String key) async {
    await init();
    return _prefs!.setString(_geminiApiKey, key);
  }

  // Get Gemini API Key
  Future<String> getGeminiKey() async {
    await init();
    return _prefs!.getString(_geminiApiKey) ?? '';
  }

  // Set Mock Firebase Mode
  Future<bool> setMockMode(bool isMock) async {
    await init();
    return _prefs!.setBool(_mockModeKey, isMock);
  }

  // Get Mock Firebase Mode (default to true so they can test out of the box!)
  Future<bool> getMockMode() async {
    await init();
    return _prefs!.getBool(_mockModeKey) ?? true;
  }

  // Save User Session Email
  Future<bool> saveSession(String email) async {
    await init();
    return _prefs!.setString(_userSessionEmail, email);
  }

  // Clear Session
  Future<bool> clearSession() async {
    await init();
    return _prefs!.remove(_userSessionEmail);
  }

  // Get User Session Email
  Future<String?> getSession() async {
    await init();
    return _prefs!.getString(_userSessionEmail);
  }
}
