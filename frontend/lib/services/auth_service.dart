import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_config.dart';

class AuthService {
  static const String _tokenKey = 'auth_jwt_token';
  static const String _userKey = 'auth_user_data';

  /// Retrieve the stored JWT token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Check if a user is currently logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Retrieve locally cached user profile
  static Future<User?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;
    try {
      return User.fromJson(jsonDecode(userJson));
    } catch (_) {
      return null;
    }
  }

  /// Store token and user data locally
  static Future<void> _saveSession(String token, User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  /// Log in student or administrator
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/login'),
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final token = data['token'];
        final user = User.fromJson(data['user']);
        await _saveSession(token, user);
        return {'success': true, 'user': user, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed. Please check credentials.'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: Cannot reach server. Ensure backend is running.'
      };
    }
  }

  /// Register a new student account
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String college,
    required String branch,
    required int graduationYear,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/register'),
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'college': college.trim(),
          'branch': branch.trim(),
          'graduation_year': graduationYear,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        final token = data['token'];
        final user = User.fromJson(data['user']);
        await _saveSession(token, user);
        return {'success': true, 'user': user, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registration failed.'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: Cannot reach server. Ensure backend is running.'
      };
    }
  }

  /// Fetch full fresh profile from backend
  static Future<User?> fetchProfile() async {
    final token = await getToken();
    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/profile'),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['profile'] != null) {
          final user = User.fromJson(data['profile']);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_userKey, jsonEncode(user.toJson()));
          return user;
        }
      }
    } catch (_) {}
    return getCachedUser();
  }

  /// Update student profile
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String college,
    required String branch,
    required int graduationYear,
  }) async {
    final token = await getToken();
    if (token == null) {
      return {'success': false, 'message': 'Not authenticated. Please log in.'};
    }

    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/profile'),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode({
          'name': name.trim(),
          'college': college.trim(),
          'branch': branch.trim(),
          'graduation_year': graduationYear,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final updatedUser = User.fromJson(data['profile']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userKey, jsonEncode(updatedUser.toJson()));
        return {'success': true, 'user': updatedUser, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update profile.'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: Cannot reach server.'
      };
    }
  }

  /// Log out and clear session data
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
