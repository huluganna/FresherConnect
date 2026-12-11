import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job_model.dart';
import 'api_config.dart';
import 'auth_service.dart';

class JobService {
  /// Fetch verified job opportunities
  /// Students receive only published jobs.
  static Future<List<JobOpportunity>> fetchJobs({
    String? search,
    String? status,
  }) async {
    try {
      final token = await AuthService.getToken();
      final queryParams = <String, String>{};

      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (status != null && status.trim().isNotEmpty) {
        queryParams['status'] = status.trim();
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/jobs').replace(
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final response = await http.get(
        uri,
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['jobs'] is List) {
          return (data['jobs'] as List)
              .map((item) => JobOpportunity.fromJson(item))
              .toList();
        }
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load job opportunities. Check network connection.');
    }
  }

  /// Fetch a single job opportunity by ID
  static Future<JobOpportunity?> getJobById(int id) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/jobs/$id'),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['job'] != null) {
          return JobOpportunity.fromJson(data['job']);
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load job details.');
    }
  }
}
