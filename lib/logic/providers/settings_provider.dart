import 'package:flutter/material.dart';
import '../../data/datasources/local_database.dart';
import '../../data/datasources/firebase_service.dart';

class SettingsProvider with ChangeNotifier {
  final FirebaseService _firebaseService;
  
  // API key no configurada desde UI. Usará modo fallback por defecto, o una key en el backend.
  final String _geminiApiKey = '';
  // Modo mock siempre desactivado para forzar la base de datos real.
  final bool _mockMode = false;

  SettingsProvider(this._firebaseService);

  String get geminiApiKey => _geminiApiKey;
  bool get mockMode => _mockMode;

  Future<void> loadSettings() async {
    notifyListeners();
  }

  Future<void> setGeminiKey(String key) async {
    // UI removida, no hace nada
  }

  Future<void> toggleMockMode(bool isMock) async {
    // UI removida, no hace nada
  }
}
