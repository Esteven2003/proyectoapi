import 'package:flutter/foundation.dart';
import '../datasources/api_client.dart';
import '../datasources/local_analyzer.dart';
import '../datasources/firebase_service.dart';
import '../models/digest_model.dart';

class DigestRepository {
  final ApiClient _apiClient = ApiClient();
  final LocalAnalyzer _analyzer = LocalAnalyzer();
  final FirebaseService _firebaseService;

  DigestRepository(this._firebaseService);

  // Watch the real-time stream of digests from Firebase (caches offline natively)
  Stream<List<DigestModel>> watchDigests() {
    return _firebaseService.streamDigests();
  }

  // Fetch external Spaceflight reports
  Future<List<Map<String, dynamic>>> fetchExternalReports() async {
    return await _apiClient.fetchExternalReports();
  }

  // Parse and add an external report to Firebase
  Future<void> digestExternalReport(Map<String, dynamic> rawReport) async {
    final String title = rawReport['title'] as String? ?? 'Noticia Externa';
    final String originalContent = rawReport['summary'] as String? ?? 'Sin contenido.';
    await addCustomReport(title, originalContent);
  }

  // Add a new custom report
  Future<void> addCustomReport(String title, String content) async {
    final String uniqueId = 'digest_${DateTime.now().millisecondsSinceEpoch}';

    // Se usa el analizador local puro
    final result = _analyzer.analyzeReport(title, content);

    final digest = DigestModel(
      id: uniqueId,
      title: title,
      originalContent: content,
      summary: result['summary'] as String,
      keyPoints: List<String>.from(result['keyPoints'] as Iterable),
      category: result['category'] as String,
      createdAt: DateTime.now(),
      isPendingSync: false,
    );

    // Firestore handles offline caching and syncing automatically
    await _firebaseService.saveDigest(digest);
  }

  Future<void> deleteAllDigests() async {
    await _firebaseService.deleteAllDigests();
  }
}
