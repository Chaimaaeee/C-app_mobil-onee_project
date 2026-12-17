
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/division.dart';
import 'auth_service.dart';
import 'user_service.dart';

class StructureService {
  static final ValueNotifier<List<Division>> divisions =
      ValueNotifier<List<Division>>([]);

  static const String _nonApplicable = '—';

  // En-têtes communs aux requêtes protégées.
  static Map<String, String> get _headers {
    final token = AuthService.token;

    if (token == null || token.isEmpty) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Convertir la réponse Laravel en JSON.
  static Map<String, dynamic> _decode(http.Response response) {
    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic>) {
      throw Exception('Réponse invalide du serveur.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        data['message'] ?? 'Une erreur est survenue.',
      );
    }

    return data;
  }

  // ---------- Lecture ----------

  static List<String> get divisionNames =>
      divisions.value.map((d) => d.nom).toList();

  static List<String> servicesOf(String divisionNom) {
    final result = divisions.value.where(
      (d) => d.nom == divisionNom,
    );

    if (result.isEmpty) return [];

    return result.first.services.map((s) => s.nom).toList();
  }

  static String? divisionOfService(String serviceNom) {
    for (final d in divisions.value) {
      if (d.services.any((s) => s.nom == serviceNom)) {
        return d.nom;
      }
    }

    return null;
  }

  static Division? divisionByName(String nom) {
    for (final d in divisions.value) {
      if (d.nom == nom) return d;
    }

    return null;
  }

  static ServiceStructure? serviceByName(String nom) {
    for (final d in divisions.value) {
      for (final s in d.services) {
        if (s.nom == nom) return s;
      }
    }

    return null;
  }

  // Charger les divisions et leurs services depuis Laravel.
  static Future<void> loadDivisions() async {
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/divisions'),
      headers: _headers,
    );

    final data = _decode(response);

    final List<dynamic> result = data['divisions'] ?? [];

    divisions.value = result.map((item) {
      return Division.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // Vérifier les doublons de divisions.
  static bool divisionExists(String nom, {String? except}) {
    final n = nom.trim().toLowerCase();

    return divisions.value.any(
      (d) =>
          d.nom.trim().toLowerCase() == n &&
          d.nom != except,
    );
  }

  // Vérifier les doublons de services.
  static bool serviceExists(String nom, {String? except}) {
    final n = nom.trim().toLowerCase();

    return divisions.value.any(
      (d) => d.services.any(
        (s) =>
            s.nom.trim().toLowerCase() == n &&
            s.nom != except,
      ),
    );
  }

  // ---------- Vérifications de suppression ----------

  static String? canDeleteDivision(String nom) {
    final division = divisionByName(nom);

    if (division == null) {
      return 'Cette division n’existe plus.';
    }

    if (division.services.isNotEmpty) {
      return 'Impossible : cette division contient des services.';
    }

    final nombre = UserService.countInDivision(nom);

    if (nombre > 0) {
      return nombre == 1
          ? 'Impossible : 1 utilisateur est rattaché à cette division.'
          : 'Impossible : $nombre utilisateurs sont rattachés à cette division.';
    }

    return null;
  }

  static String? canDeleteService(String nom) {
    final nombre = UserService.countInService(nom);

    if (nombre > 0) {
      return nombre == 1
          ? 'Impossible : 1 utilisateur est rattaché à ce service.'
          : 'Impossible : $nombre utilisateurs sont rattachés à ce service.';
    }

    return null;
  }

  // ---------- Divisions ----------

  static Future<void> addDivision(String nom) async {
    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/divisions'),
      headers: _headers,
      body: jsonEncode({
        'nom_division': nom.trim(),
      }),
    );

    _decode(response);
    await loadDivisions();
  }

  static Future<void> renameDivision(
    int id,
    String ancien,
    String nouveau,
  ) async {
    final response = await http.put(
      Uri.parse('${AuthService.baseUrl}/divisions/$id'),
      headers: _headers,
      body: jsonEncode({
        'nom_division': nouveau.trim(),
      }),
    );

    _decode(response);

    UserService.renameDivision(ancien, nouveau.trim());

    await loadDivisions();
  }

  static Future<void> deleteDivision(
    int id,
    String nom,
  ) async {
    final response = await http.delete(
      Uri.parse('${AuthService.baseUrl}/divisions/$id'),
      headers: _headers,
    );

    _decode(response);
    divisions.value = divisions.value
        .where((d) => d.id != id)
        .toList();
  }

  // ---------- Services ----------

  static Future<void> addService(
    String divisionNom,
    String serviceNom,
  ) async {
    final division = divisionByName(divisionNom);

    if (division == null) {
      throw Exception('Division introuvable.');
    }

    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/services'),
      headers: _headers,
      body: jsonEncode({
        'nom_service': serviceNom.trim(),
        'division_id': division.id,
      }),
    );

    _decode(response);
    await loadDivisions();
  }

  static Future<void> updateService(
    int serviceId,
    String ancien,
    String nouveau,
    String divisionNom,
  ) async {
    final division = divisionByName(divisionNom);

    if (division == null) {
      throw Exception('Division introuvable.');
    }

    final response = await http.put(
      Uri.parse('${AuthService.baseUrl}/services/$serviceId'),
      headers: _headers,
      body: jsonEncode({
        'nom_service': nouveau.trim(),
        'division_id': division.id,
      }),
    );

    _decode(response);

    UserService.renameService(
      ancien,
      nouveau.trim(),
      divisionNom,
    );

    await loadDivisions();
  }

  static Future<void> deleteService(
    int serviceId,
  ) async {
    final response = await http.delete(
      Uri.parse('${AuthService.baseUrl}/services/$serviceId'),
      headers: _headers,
    );

    _decode(response);

    await loadDivisions();
  }
}
