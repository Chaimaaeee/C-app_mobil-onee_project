import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/user_filter.dart';
import '../models/user_role.dart';

// Service : les comptes utilisateurs gérés par l'administrateur.
// Pour l'instant : des données de test en mémoire.
// Plus tard : ce fichier ira chercher les comptes sur le serveur.
class UserService {
  // La liste des comptes. Les pages qui l'écoutent se mettent à jour
  // toutes seules quand elle change (ajout, modification, suppression).
  static final ValueNotifier<List<AppUser>> users =
      ValueNotifier<List<AppUser>>([
    const AppUser(
      matricule: '2006',
      nom: 'Adam Sadiki',
      role: UserRole.admin,
      service: 'Services RH',
      division: 'Division Ressources',
      responsable: 'Faida Zahira',
      situation: 'Titulaire',
      soldeConge: 22,
      telephone: '0796657434',
      email: 'a.sadiki@onee.ma',
      emailResponsable: 'admin.sadiki@onee.ma',
    ),
    const AppUser(
      matricule: '1963',
      nom: 'Alaoui Mustapha',
      role: UserRole.chefDivision,
      service: '—',
      division: 'Division Ressources',
      responsable: 'Hajji Khalil',
      situation: 'Titulaire',
      soldeConge: 25,
      telephone: '0622471561',
      email: 'm.alaoui@onee.ma',
      emailResponsable: 'resp.alaoui@onee.ma',
    ),
    const AppUser(
      matricule: '247643',
      nom: 'Ali Abidi',
      role: UserRole.agent,
      service: 'Services RH',
      division: 'Division Ressources',
      responsable: 'Faida Zahira',
      situation: 'Titulaire',
      soldeConge: 17,
      telephone: '0676543267',
      email: 'ali.abidi@onee.ma',
    ),
    const AppUser(
      matricule: '2016',
      nom: 'Amine Chin',
      role: UserRole.chefService,
      service: 'Service Maintenance',
      division: 'Division Industrielle',
      responsable: 'Youssef Dkhil',
      situation: 'Titulaire',
      soldeConge: 18,
      telephone: '0697654321',
      email: 'a.chin@onee.ma',
      emailResponsable: 'resp.chin@onee.ma',
    ),
    const AppUser(
      matricule: '986527',
      nom: 'Aymen Zahiri',
      role: UserRole.agent,
      service: 'Service Maintenance',
      division: 'Division Industrielle',
      responsable: 'Amine Chin',
      situation: 'Titulaire',
      soldeConge: 23,
      telephone: '0620543278',
      email: 'a.zahiri@onee.ma',
    ),
    const AppUser(
      matricule: '2012',
      nom: 'Faida Zahira',
      role: UserRole.chefService,
      service: 'Services RH',
      division: 'Division Ressources',
      responsable: 'Alaoui Mustapha',
      situation: 'Titulaire',
      soldeConge: 31,
      telephone: '0678654392',
      email: 'f.zahira@onee.ma',
      emailResponsable: 'resp.zahira@onee.ma',
    ),
  ]);

  // La liste filtrée : par texte (nom ou matricule) et par rôle.
  static List<AppUser> filtered({
    String query = '',
    UserFilter filter = UserFilter.tous,
  }) {
    final q = query.trim().toLowerCase();
    return users.value.where((u) {
      final matchesQuery =
          q.isEmpty || u.nom.toLowerCase().contains(q) || u.matricule.contains(q);
      return matchesQuery && filter.matches(u);
    }).toList();
  }

  // Vrai si ce matricule existe déjà.
  static bool matriculeExists(String matricule) {
    return users.value.any((u) => u.matricule == matricule.trim());
  }

  // Vrai si cet e-mail est déjà utilisé (compte personnel ou responsable).
  static bool emailExists(String email) {
    final e = email.trim().toLowerCase();
    return users.value.any((u) =>
        u.email.toLowerCase() == e || u.emailResponsable?.toLowerCase() == e);
  }

  // Les noms des personnes qui peuvent être "responsable" d'un utilisateur :
  // tout le monde sauf les simples agents et le service moyens communs.
  static List<String> responsables() {
    return [
      for (final u in users.value)
        if (u.role != UserRole.agent && u.role != UserRole.smc) u.nom,
    ];
  }

  // Ajoute un compte en haut de la liste.
  // Les mots de passe ne sont PAS gardés dans AppUser : plus tard, ils seront
  // envoyés au serveur avec les autres informations.
  static Future<void> add(
    AppUser user, {
    required String passwordPersonnel,
    String? passwordResponsable,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400)); // serveur simulé
    users.value = [user, ...users.value];
  }

  // Combien d'utilisateurs sont dans cette division / ce service ?
  static int countInDivision(String division) =>
      users.value.where((u) => u.division == division).length;

  static int countInService(String service) =>
      users.value.where((u) => u.service == service).length;

  // Quand une division est renommée, ses utilisateurs suivent.
  static void renameDivision(String ancien, String nouveau) {
    users.value = [
      for (final u in users.value)
        u.division == ancien ? u.copyWith(division: nouveau) : u,
    ];
  }

  // Quand un service est renommé (ou déplacé dans une autre division),
  // ses utilisateurs suivent.
  static void renameService(String ancien, String nouveau, String division) {
    users.value = [
      for (final u in users.value)
        u.service == ancien ? u.copyWith(service: nouveau, division: division) : u,
    ];
  }
}