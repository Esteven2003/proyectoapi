import 'package:flutter/material.dart';
import '../../data/datasources/firebase_service.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated, authenticating }

class AuthProvider with ChangeNotifier {
  final FirebaseService _firebaseService;
  AuthStatus _status = AuthStatus.uninitialized;
  String? _userEmail;
  String? _errorMessage;

  AuthProvider(this._firebaseService) {
    _loadCurrentUser();
  }

  AuthStatus get status => _status;
  String? get userEmail => _userEmail;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AuthStatus.authenticating;

  // Load the current active session
  Future<void> _loadCurrentUser() async {
    final email = await _firebaseService.getCurrentUserEmail();
    if (email != null) {
      _userEmail = email;
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // Sign In with email and password
  Future<bool> signIn(String email, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _firebaseService.signIn(email, password);
      if (success) {
        _userEmail = email;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    _status = AuthStatus.unauthenticated;
    notifyListeners();
    return false;
  }

  // Register with email and password
  Future<bool> register(String email, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _firebaseService.register(email, password);
      if (success) {
        _userEmail = email;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    _status = AuthStatus.unauthenticated;
    notifyListeners();
    return false;
  }

  // Sign Out
  Future<void> signOut() async {
    await _firebaseService.signOut();
    _userEmail = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // Clear errors
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
