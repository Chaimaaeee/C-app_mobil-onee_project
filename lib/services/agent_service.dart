import 'package:flutter/material.dart';

import '../models/agent.dart';

// Service : donne les informations de l'agent connecté.
// Pour l'instant ce sont des données de test.
// Plus tard, ce fichier ira chercher les vraies données sur le serveur.
class AgentService {
  // L'agent actuel. ValueNotifier prévient les pages quand il change
  // (par exemple après la modification du téléphone).
  static final ValueNotifier<Agent> current = ValueNotifier<Agent>(
    const Agent(
      nom: 'Ali Abidi',
      role: 'Agent',
      service: 'Services RH',
      division: 'Division Ressources',
      direction: 'Direction Régionale',
      situation: 'Titulaire',
      email: 'ali.abidi@onee.ma',
      telephone: '+212 535 00 00 00',
      adresse: 'Nador',
      soldeDisponible: 17,
      soldeAnnuel: 22,
    ),
  );

  // Raccourci : l'agent actuel (les autres pages utilisent AgentService.agent).
  static Agent get agent => current.value;

  // Modifie le téléphone et l'adresse.
  static Future<void> updateContact({
    required String telephone,
    required String adresse,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400)); // serveur simulé
    current.value =
        current.value.copyWith(telephone: telephone, adresse: adresse);
  }
}
