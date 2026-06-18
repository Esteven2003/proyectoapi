import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../data/models/digest_model.dart';
import '../../data/repositories/digest_repository.dart';

class DigestProvider with ChangeNotifier {
  final DigestRepository _repository;
  
  List<DigestModel> _digests = [];
  List<Map<String, dynamic>> _externalReports = [];
  
  bool _isLoading = false;
  bool _isOnline = true;
  String? _errorMessage;

  StreamSubscription<List<DigestModel>>? _digestSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  DigestProvider(this._repository) {
    _initConnectivity();
    _startWatchingDigests();
  }

  List<DigestModel> get digests => _digests;
  List<Map<String, dynamic>> get externalReports => _externalReports;
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;
  bool get isSyncing => false; // Sincronización manejada nativamente por Firebase
  String? get errorMessage => _errorMessage;

  // Initialize connectivity listener for UI
  Future<void> _initConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _isOnline = !results.contains(ConnectivityResult.none);
    notifyListeners();

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _isOnline = !results.contains(ConnectivityResult.none);
      notifyListeners();
    });
  }

  // Watch Firestore digests collection
  void _startWatchingDigests() {
    _digestSubscription?.cancel();
    _digestSubscription = _repository.watchDigests().listen((list) {
      _digests = list;
      notifyListeners();
    }, onError: (err) {
      _errorMessage = err.toString();
      notifyListeners();
    });
  }

  // Fetch Spaceflight news reports from external REST API
  Future<void> fetchExternalReports() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _externalReports = await _repository.fetchExternalReports();
    } catch (e) {
      _errorMessage = 'Failed to load external reports: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Import/Digest an external report
  Future<bool> digestExternalReport(Map<String, dynamic> rawReport) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.digestExternalReport(rawReport);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Create a new custom report
  Future<bool> addCustomReport(String title, String content) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.addCustomReport(title, content);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteAllDigests() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteAllDigests();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _digestSubscription?.cancel();
    super.dispose();
  }
}
