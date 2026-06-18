import 'package:dio/dio.dart';

class ApiClient {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  // Fetch articles from Spaceflight News API v4
  Future<List<Map<String, dynamic>>> fetchExternalReports() async {
    try {
      final response = await _dio.get(
        'https://api.spaceflightnewsapi.net/v4/articles/',
        queryParameters: {'limit': 10},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('results')) {
          final results = data['results'] as List;
          return results.map((item) => item as Map<String, dynamic>).toList();
        }
      }
      return [];
    } catch (e) {
      // In case of error (e.g. offline), return empty or throw
      rethrow;
    }
  }
}
