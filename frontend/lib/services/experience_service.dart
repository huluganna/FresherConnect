import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/experience_model.dart';
import 'api_config.dart';
import 'auth_service.dart';

class ExperienceService {
  /// Fetch all interview experiences, optionally filtering by company name
  static Future<List<InterviewExperience>> fetchExperiences({String? company}) async {
    try {
      String url = '${ApiConfig.baseUrl}/experiences';
      if (company != null && company.trim().isNotEmpty) {
        url += '?company=${Uri.encodeComponent(company.trim())}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['experiences'] is List) {
          return (data['experiences'] as List)
              .map((item) => InterviewExperience.fromJson(item))
              .toList();
        }
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load interview experiences. Check network connection.');
    }
  }

  /// Fetch a single interview experience by ID
  static Future<InterviewExperience?> getExperienceById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/experiences/$id'),
        headers: ApiConfig.headers(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['experience'] != null) {
          return InterviewExperience.fromJson(data['experience']);
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load experience details.');
    }
  }

  /// Submit a new interview experience
  static Future<Map<String, dynamic>> submitExperience({
    required String companyName,
    String? companyWebsite,
    required String jobRole,
    required String interviewDate,
    required int roundsCount,
    required String questions,
    required String difficulty,
    required String experience,
    required String preparationTips,
  }) async {
    final token = await AuthService.getToken();
    if (token == null) {
      return {'success': false, 'message': 'You must be logged in to share an experience.'};
    }

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/experiences'),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode({
          'company_name': companyName.trim(),
          'company_website': companyWebsite?.trim(),
          'job_role': jobRole.trim(),
          'interview_date': interviewDate,
          'rounds_count': roundsCount,
          'questions': questions.trim(),
          'difficulty': difficulty,
          'experience': experience.trim(),
          'preparation_tips': preparationTips.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return {
          'success': true,
          'message': data['message'] ?? 'Experience submitted successfully!'
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to submit interview experience.'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: Cannot reach server.'
      };
    }
  }
}
