import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../firebase_options.dart';
import '../models/digest_model.dart';
import 'local_database.dart';

class FirebaseService {
  bool _firebaseAvailable = false;
  FirebaseAuth? _auth;
  FirebaseFirestore? _db;

  // Key for local mock database storage
  static const String _mockFirestoreKey = 'mock_firestore_digests';

  // Initialize Firebase (safely catch configuration/missing file issues)
  Future<void> init() async {
    // Modo Mock removido, siempre intentará conectar a Firebase real.

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _auth = FirebaseAuth.instance;
      _db = FirebaseFirestore.instance;
      
      // Enable Firestore offline persistence
      _db!.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      
      _firebaseAvailable = true;
    } catch (e) {
      debugPrint('Firebase Initialization Error: $e. Running in Fallback/Simulation mode.');
      _firebaseAvailable = false;
    }
  }

  bool get isRealFirebaseActive => _firebaseAvailable;

  // --- AUTHENTICATION ---

  // Check if a user is logged in
  Future<String?> getCurrentUserEmail() async {
    if (_firebaseAvailable && _auth != null) {
      return _auth!.currentUser?.email;
    }
    // Fallback to local session
    return await LocalDatabase.instance.getSession();
  }

  // Register with Email and Password
  Future<bool> register(String email, String password) async {
    if (_firebaseAvailable && _auth != null) {
      try {
        await _auth!.createUserWithEmailAndPassword(email: email, password: password);
        await LocalDatabase.instance.saveSession(email);
        return true;
      } on FirebaseAuthException catch (e) {
        throw _translateAuthError(e);
      } catch (e) {
        rethrow;
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 800));
      await LocalDatabase.instance.saveSession(email);
      return true;
    }
  }

  // Sign In with Email and Password
  Future<bool> signIn(String email, String password) async {
    if (_firebaseAvailable && _auth != null) {
      try {
        await _auth!.signInWithEmailAndPassword(email: email, password: password);
        await LocalDatabase.instance.saveSession(email);
        return true;
      } on FirebaseAuthException catch (e) {
        throw _translateAuthError(e);
      } catch (e) {
        rethrow;
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 800));
      await LocalDatabase.instance.saveSession(email);
      return true;
    }
  }

  Exception _translateAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'too-many-requests':
        return Exception('Demasiados intentos por seguridad. Por favor, inténtalo más tarde o cambia de red (WiFi a Datos).');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return Exception('Correo o contraseña incorrectos.');
      case 'email-already-in-use':
        return Exception('El correo ya está registrado.');
      case 'weak-password':
        return Exception('La contraseña debe tener al menos 6 caracteres.');
      case 'invalid-email':
        return Exception('El formato del correo es inválido.');
      default:
        return Exception('Error de ingreso. Intenta de nuevo.');
    }
  }

  // Sign Out
  Future<void> signOut() async {
    if (_firebaseAvailable && _auth != null) {
      await _auth!.signOut();
    }
    await LocalDatabase.instance.clearSession();
  }

  // --- FIRESTORE DATABASE ---

  // Stream digests (realtime updates, supports offline automatically in Firebase)
  Stream<List<DigestModel>> streamDigests() {
    if (_firebaseAvailable && _db != null) {
      return _db!
          .collection('digests')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return DigestModel.fromJson(data);
        }).toList();
      });
    } else {
      // Return a simulated stream backed by shared preferences mock db
      return Stream.periodic(const Duration(seconds: 2)).asyncMap((_) async {
        return await _getMockDigests();
      });
    }
  }

  // Save digest to remote database
  Future<void> saveDigest(DigestModel digest) async {
    if (_firebaseAvailable && _db != null) {
      try {
        // Firebase Firestore handles offline queue out of the box
        await _db!.collection('digests').doc(digest.id.isEmpty ? null : digest.id).set(digest.toJson());
      } catch (e) {
        debugPrint('Firestore save queued locally (offline mode): $e');
        rethrow;
      }
    } else {
      // Save to simulation database (SharedPreferences)
      final digests = await _getMockDigests();
      final index = digests.indexWhere((d) => d.id == digest.id);
      if (index >= 0) {
        digests[index] = digest;
      } else {
        digests.insert(0, digest);
      }
      await _saveMockDigests(digests);
    }
  }

  // Delete all digests
  Future<void> deleteAllDigests() async {
    if (_firebaseAvailable && _db != null) {
      final snapshot = await _db!.collection('digests').get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } else {
      await _saveMockDigests([]);
    }
  }

  // Helper: read mock database
  Future<List<DigestModel>> _getMockDigests() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_mockFirestoreKey);
    if (jsonStr == null) {
      return _getInitialMockData();
    }
    try {
      final list = jsonDecode(jsonStr) as List;
      return list.map((item) => DigestModel.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      return _getInitialMockData();
    }
  }

  // Helper: write mock database
  Future<void> _saveMockDigests(List<DigestModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(list.map((d) => d.toJson()).toList());
    await prefs.setString(_mockFirestoreKey, jsonStr);
  }

  // Initial mock data to look good on first run
  List<DigestModel> _getInitialMockData() {
    return [
      DigestModel(
        id: 'mock-1',
        title: 'Starship Flight 5 Technical Analysis',
        originalContent: 'SpaceX completed its fifth test flight of Starship on October 13, achieving the historic catch of the Super Heavy booster back at the launch tower using the mechazilla arms. The flight demonstrated improvements in heat shield design and precision landing.',
        summary: 'SpaceX achieved a historical milestone by catching the Super Heavy booster using launch tower arms during Starship Flight 5. The mission validated upgraded heat shields and landing precision.',
        keyPoints: [
          'Historic first-ever booster catch using launch tower mechazilla arms.',
          'Flight took place on October 13 from Starbase, Texas.',
          'Demonstrated key heat shield improvements and steering controls.'
        ],
        category: 'Space',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      DigestModel(
        id: 'mock-2',
        title: 'Quantum Computing Encryption Milestones',
        originalContent: 'Researchers have published details about a new 1000-qubit quantum processor that successfully completed basic logical qubit operations. This speeds up timeline predictions for when quantum systems can crack RSA-2048 encryption, stressing the need for immediate post-quantum cryptography.',
        summary: 'A new 1000-qubit processor shows advances in logical qubit execution. This shifts the timeline for breaking traditional RSA encryption, highlighting the urgency of adopting post-quantum security standardizations.',
        keyPoints: [
          '1000-qubit threshold surpassed for basic operations.',
          'Accelerates vulnerability timelines for standard RSA-2048 encryption.',
          'Requires immediate industry transition to post-quantum standards.'
        ],
        category: 'Technology',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}
