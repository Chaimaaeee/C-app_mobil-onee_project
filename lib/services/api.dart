import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class Api {
  static Future<Map<String, dynamic>> call(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
  }) async {
    final token = AuthService.token;
    if (token == null) throw Exception('Session expirée');
    final request = http.Request(
      method,
      Uri.parse('${AuthService.baseUrl}$path'),
    );
    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    final response = await request
        .send()
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 20));
    if (token != AuthService.token) throw Exception('La session a changé');
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Erreur serveur (${response.statusCode})',
      );
    }
    return data;
  }

  static Future<List<Map<String, dynamic>>> list(String path) async =>
      ((await call(path))['data'] as List).cast<Map<String, dynamic>>();
  static String date(DateTime d) => d.toIso8601String().split('T').first;
  static DateTime day(String value) => DateTime.parse(value.substring(0, 10));
}
