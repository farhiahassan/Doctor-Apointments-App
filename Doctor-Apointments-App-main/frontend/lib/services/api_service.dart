import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';

class ApiService {
  static Future<Map<String, dynamic>> login(String emailOrPhone, String password) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "emailOrPhone": emailOrPhone,
        "password": password,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> register(
      String fullName, String emailOrPhone, String password, String role) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "fullName": fullName,
        "emailOrPhone": emailOrPhone,
        "password": password,
        "role": role,
      }),
    );

    return jsonDecode(response.body);
  }
}
