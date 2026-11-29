import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  // Gunakan 10.0.2.2 untuk Android Emulator
  // Jika memakai HP fisik via Wi-Fi, ganti dengan IPv4 laptop (misal: http://192.168.1.10/spendly-api/api)
  static const String baseUrl = 'http://10.0.2.2/spendly-api/api';

  static Future<Map<String, dynamic>> get(
    String endpoint, [
    Map<String, String>? params,
  ]) async {
    final uri = Uri.parse('$baseUrl/$endpoint')
        .replace(queryParameters: params);
    final response = await http.get(uri);
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse('$baseUrl/$endpoint');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse('$baseUrl/$endpoint');
    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> delete(String endpoint, int id) async {
    final uri = Uri.parse('$baseUrl/$endpoint?id=$id');
    final response = await http.delete(uri);
    return _handleResponse(response);
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final raw = response.body.trim();
    final jsonStart = raw.indexOf('{');
    if (jsonStart == -1) {
      throw Exception(
        'Server error (HTTP ${response.statusCode}). Cek file PHP di Laragon.',
      );
    }

    final decoded =
        jsonDecode(raw.substring(jsonStart)) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    throw Exception(decoded['message'] ?? 'Terjadi kesalahan pada server');
  }
}
