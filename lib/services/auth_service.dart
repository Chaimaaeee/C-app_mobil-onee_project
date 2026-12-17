

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';

class AuthService {
  // Pour Flutter Web sur le même ordinateur que Laravel.
  static const String baseUrl =
      'http://127.0.0.1:8000/api';

  static const String _tokenKey = 'auth_token';

  static AuthUser? currentUser;

  static String? _token;

  static String? get token => _token;

  // Connexion Laravel.
  static Future<AuthUser?> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login');

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 ||
        data['success'] != true) {
      if (response.statusCode == 401) {
        return null;
      }

      throw Exception(
        data['message'] ?? 'Erreur de connexion.',
      );
    }

    final receivedToken = data['token']?.toString();

    if (receivedToken == null || receivedToken.isEmpty) {
      throw Exception('Token Sanctum absent.');
    }

    final userJson =
        Map<String, dynamic>.from(data['user']);

    final user = AuthUser.fromJson(
      userJson,
      token: receivedToken,
    );

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, receivedToken);

    _token = receivedToken;
    currentUser = user;

    return user;
  }

  // Récupérer le profil connecté.
  static Future<AuthUser?> getMe() async {
    final prefs = await SharedPreferences.getInstance();

    _token ??= prefs.getString(_tokenKey);

    if (_token == null) return null;

    final response = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode != 200) {
      await logout();
      return null;
    }

    final data = jsonDecode(response.body);

    final userJson =
        Map<String, dynamic>.from(data['user']);

    currentUser = AuthUser.fromJson(
      userJson,
      token: _token,
    );

    return currentUser;
  }

  // Déconnexion Laravel.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    if (_token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $_token',
          },
        );
      } catch (_) {
        // Nettoyage local même si le serveur est inaccessible.
      }
    }

    await prefs.remove(_tokenKey);

    _token = null;
    currentUser = null;
  }
}
