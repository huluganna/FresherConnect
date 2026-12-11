import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  /// Base API URL dynamically determined by platform.
  /// Android Emulator accesses localhost via 10.0.2.2.
  /// Web, Desktop, and physical devices can connect via localhost or IP.
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:5000/api';
      }
    } catch (_) {
      // In case Platform check is unsupported on a custom platform
    }
    return 'http://localhost:5000/api';
  }

  /// Builds standard JSON headers, injecting JWT Bearer token when provided
  static Map<String, String> headers({String? token}) {
    final Map<String, String> h = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      h['Authorization'] = 'Bearer $token';
    }
    return h;
  }
}
