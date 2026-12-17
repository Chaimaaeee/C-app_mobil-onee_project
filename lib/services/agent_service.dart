import 'package:flutter/material.dart';
import '../models/agent.dart';
import '../models/auth_user.dart';
import 'api.dart';

class AgentService {
  static final current = ValueNotifier<Agent>(_profile(null));
  static Agent get agent => current.value;
  static Agent _profile(AuthUser? user) {
    final a = user?.agent ?? {};
    final s = a['solde'];
    return Agent(
      nom: "${a['prenom'] ?? ''} ${a['nom'] ?? ''}".trim(),
      role: user?.role.name ?? '',
      service: a['service']?['nom_service'] ?? '—',
      division: a['division']?['nom_division'] ?? '—',
      direction: '—',
      situation: a['situation'] ?? '—',
      email: user?.email ?? '',
      telephone: a['telephone'] ?? '',
      adresse: a['adresse'] ?? '',
      soldeDisponible: num.tryParse("${s?['solde_disponible']}") ?? 0,
      soldeAnnuel: num.tryParse("${s?['solde_annuel']}") ?? 0,
    );
  }

  static void setUser(AuthUser? user) => current.value = _profile(user);
  static Future<void> updateContact({
    required String telephone,
    required String adresse,
  }) async {
    final result = await Api.call(
      '/me/contact',
      method: 'PUT',
      body: {'telephone': telephone, 'adresse': adresse},
    );
    setUser(AuthUser.fromJson(result['user']));
  }
}
