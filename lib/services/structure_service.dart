import 'package:flutter/material.dart';

import '../models/division.dart';
import 'user_service.dart';

// Service : les divisions de l'entreprise et leurs services.
// Pour l'instant : des données de test en mémoire.
// Plus tard : ce fichier enverra les changements au serveur.
class StructureService {
  // La liste des divisions. Les pages qui l'écoutent se mettent à jour
  // toutes seules quand elle change.
  static final ValueNotifier<List<Division>> divisions =
      ValueNotifier<List<Division>>([
    const Division(
      nom: 'Division Achats',
      services: ['Service Achats et Approvisionnement'],
    ),
    const Division(
      nom: 'Division Développement',
      services: ['Service Études et Topographie'],
    ),
    const Division(
      nom: 'Division Finance',
      services: ['Service Commercial', 'Service Finance et Comptabilité'],
    ),
    const Division(
      nom: 'Division Industrielle',
      services: ['Service Maintenance', 'Service Gestion des Stocks'],
    ),
    const Division(
      nom: 'Division Ressources',
      services: ['Services RH'],
    ),
  ]);

  // ---------- Lecture ----------

  // Les noms des divisions (pour les listes déroulantes).
  static List<String> get divisionNames =>
      [for (final d in divisions.value) d.nom];

  // Les services d'UNE division (liste vide si la division est inconnue).
  static List<String> servicesOf(String divisionNom) {
    for (final d in divisions.value) {
      if (d.nom == divisionNom) return d.services;
    }
    return [];
  }

  // Le nom de la division qui contient ce service (null si introuvable).
  static String? divisionOfService(String serviceNom) {
    for (final d in divisions.value) {
      if (d.services.contains(serviceNom)) return d.nom;
    }
    return null;
  }

  // Vrai si une division porte déjà ce nom (majuscules ignorées).
  // [except] : le nom actuel, quand on modifie (pour ne pas se bloquer soi-même).
  static bool divisionExists(String nom, {String? except}) {
    final n = nom.trim().toLowerCase();
    return divisions.value
        .any((d) => d.nom.toLowerCase() == n && d.nom != except);
  }

  // Vrai si un service porte déjà ce nom, dans n'importe quelle division.
  static bool serviceExists(String nom, {String? except}) {
    final n = nom.trim().toLowerCase();
    return divisions.value.any(
      (d) => d.services.any((s) => s.toLowerCase() == n && s != except),
    );
  }

  // ---------- Divisions ----------

  static void addDivision(String nom) {
    divisions.value = [
      ...divisions.value,
      Division(nom: nom.trim(), services: const []),
    ];
  }

  // Renomme la division ; ses utilisateurs sont mis à jour aussi.
  static void renameDivision(String ancien, String nouveau) {
    final n = nouveau.trim();
    divisions.value = [
      for (final d in divisions.value)
        d.nom == ancien ? d.copyWith(nom: n) : d,
    ];
    UserService.renameDivision(ancien, n);
  }

  static void deleteDivision(String nom) {
    divisions.value = [
      for (final d in divisions.value)
        if (d.nom != nom) d,
    ];
  }

  // ---------- Services ----------

  static void addService(String divisionNom, String serviceNom) {
    divisions.value = [
      for (final d in divisions.value)
        d.nom == divisionNom
            ? d.copyWith(services: [...d.services, serviceNom.trim()])
            : d,
    ];
  }

  // Modifie un service : son nom et/ou sa division.
  // Ses utilisateurs sont mis à jour aussi.
  static void updateService(String ancien, String nouveau, String divisionNom) {
    final n = nouveau.trim();
    divisions.value = [
      for (final d in divisions.value)
        if (d.nom == divisionNom)
          // Division choisie : on remplace sur place, ou on ajoute à la fin.
          d.copyWith(
            services: d.services.contains(ancien)
                ? [for (final s in d.services) s == ancien ? n : s]
                : [...d.services, n],
          )
        else
          // Les autres divisions : on retire l'ancien service s'il y était.
          d.copyWith(services: [
            for (final s in d.services)
              if (s != ancien) s,
          ]),
    ];
    UserService.renameService(ancien, n, divisionNom);
  }

  static void deleteService(String nom) {
    divisions.value = [
      for (final d in divisions.value)
        d.copyWith(services: [
          for (final s in d.services)
            if (s != nom) s,
        ]),
    ];
  }
}