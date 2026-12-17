import 'dart:convert';
import '../models/user_role.dart';
import 'agent_service.dart';
import 'smc/mission_request_service.dart';
import 'validated_request_service.dart';
import 'manager_service.dart';
import 'notification_service.dart';
import 'request_service.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';

class AuthService {
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static void _clear() {
    AgentService.setUser(null);
    RequestService.requests.value = [];
    NotificationService.notifications.value = [];
    ManagerService.instance.clear();
    AdminRequestService.clear();
    MissionRequestService.instance.clear();
  }

  static Future<void> _load(AuthUser user) async {
    _clear();
    AgentService.setUser(user);
    if (user.isPersonalAccount) {
      await Future.wait([
        RequestService.refresh(),
        NotificationService.refresh(),
      ]);
    } else if (user.isAdmin) {
      await AdminRequestService.refresh();
    } else if (user.role == UserRole.smc) {
      await MissionRequestService.instance.refresh();
    } else if ([
      UserRole.chefService,
      UserRole.chefDivision,
      UserRole.directeur,
    ].contains(user.role)) {
      await ManagerService.instance.refresh();
    }
  }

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

    final response = await http
        .post(
          url,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 20));

    final data = jsonDecode(utf8.decode(response.bodyBytes));

    if (response.statusCode != 200 || data['success'] != true) {
      if (response.statusCode == 401) {
        return null;
      }

      throw Exception(data['message'] ?? 'Erreur de connexion.');
    }

    final receivedToken = data['token']?.toString();

    if (receivedToken == null || receivedToken.isEmpty) {
      throw Exception('Token Sanctum absent.');
    }

    final userJson = Map<String, dynamic>.from(data['user']);

    final user = AuthUser.fromJson(userJson, token: receivedToken);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, receivedToken);

    _token = receivedToken;
    currentUser = user;
    try {
      await _load(user);
    } catch (_) {
      await logout();
      rethrow;
    }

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

    if (response.statusCode == 401) {
      await logout();
      return null;
    }

    if (response.statusCode != 200) throw Exception("Profil indisponible");
    final data = jsonDecode(utf8.decode(response.bodyBytes));

    final userJson = Map<String, dynamic>.from(data['user']);

    currentUser = AuthUser.fromJson(userJson, token: _token);

    await _load(currentUser!);
    return currentUser;
  }

  // Déconnexion Laravel.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    if (_token != null) {
      try {
        await http
            .post(
              Uri.parse('$baseUrl/logout'),
              headers: {
                'Accept': 'application/json',
                'Authorization': 'Bearer $_token',
              },
            )
            .timeout(const Duration(seconds: 5));
      } catch (_) {
        // Nettoyage local même si le serveur est inaccessible.
      }
    }

    await prefs.remove(_tokenKey);

    _token = null;
    currentUser = null;
    _clear();
  }
}
