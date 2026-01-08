import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "http://10.0.2.2:3000/api";

  /// ✅ SAFE HEADERS (never crashes)
  static Future<Map<String, String>> _headers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      return {
        "Content-Type": "application/json",
        if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
      };
    } catch (_) {
      // fallback if platform channel fails
      return {"Content-Type": "application/json"};
    }
  }

  /// ✅ SAFE POST
  static Future<ApiResponse> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl$endpoint"),
        headers: await _headers(),
        body: jsonEncode(body),
      );

      return ApiResponse(
        status: res.statusCode,
        data: res.body.isNotEmpty ? jsonDecode(res.body) : null,
      );
    } catch (e) {
      return ApiResponse(status: 0, error: "Network error");
    }
  }

  /// ✅ SAFE GET
  static Future<ApiResponse> get(
    String endpoint, {
    Map<String, String>? params,
  }) async {
    try {
      final uri = Uri.parse(
        "$baseUrl$endpoint",
      ).replace(queryParameters: params);

      final res = await http.get(uri, headers: await _headers());

      return ApiResponse(
        status: res.statusCode,
        data: res.body.isNotEmpty ? jsonDecode(res.body) : null,
      );
    } catch (_) {
      return ApiResponse(status: 0, error: "Network error");
    }
  }

  /// 🔹 PUT
  static Future<ApiResponse> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http.put(
        Uri.parse("$baseUrl$endpoint"),
        headers: await _headers(),
        body: jsonEncode(body),
      );

      return ApiResponse(
        status: res.statusCode,
        data: res.body.isNotEmpty ? jsonDecode(res.body) : null,
      );
    } catch (_) {
      return ApiResponse(status: 0, error: "Network error");
    }
  }

  /// 🔹 DELETE
  static Future<ApiResponse> delete(String endpoint) async {
    try {
      final res = await http.delete(
        Uri.parse("$baseUrl$endpoint"),
        headers: await _headers(),
      );

      return ApiResponse(
        status: res.statusCode,
        data: res.body.isNotEmpty ? jsonDecode(res.body) : null,
      );
    } catch (_) {
      return ApiResponse(status: 0, error: "Network error");
    }
  }
}

/// 🔒 STANDARD API RESPONSE (USED EVERYWHERE)
class ApiResponse {
  final int status;
  final dynamic data;
  final String? error;

  ApiResponse({required this.status, this.data, this.error});

  bool get success => status >= 200 && status < 300;
}
