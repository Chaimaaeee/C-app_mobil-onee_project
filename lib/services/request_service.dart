import 'package:flutter/material.dart';
import '../../models/conge_request.dart';
import '../../models/mission_request.dart';
import '../../models/request_item.dart';

// Service : gère les demandes de l'agent.
// Pour l'instant tout reste en mémoire (rien n'est enregistré sur un serveur).
class RequestService {
  // La liste de toutes les demandes (congés et missions mélangés).
  // ValueNotifier prévient les pages qui l'écoutent dès qu'elle change.
  static final ValueNotifier<List<RequestItem>> requests =
      ValueNotifier<List<RequestItem>>([
    // ---- Congés (mêmes données que sur le site) ----
    RequestItem(
      kind: RequestKind.conge,
      title: 'Congé exceptionnel',
      type: 'Exceptionnel',
      dateDebut: DateTime(2026, 8, 26),
      dateFin: DateTime(2026, 8, 28),
      status: RequestStatus.refusee,
      motif: 'Événement familial',
    ),
    RequestItem(
      kind: RequestKind.conge,
      title: 'Congé annuel',
      type: 'Annuel',
      dateDebut: DateTime(2026, 8, 24),
      dateFin: DateTime(2026, 8, 27),
      status: RequestStatus.validee,
      remplacant: 'Karim Alami',
    ),
    RequestItem(
      kind: RequestKind.conge,
      title: 'Congé maladie',
      type: 'Maladie',
      dateDebut: DateTime(2026, 8, 17),
      dateFin: DateTime(2026, 8, 21),
      status: RequestStatus.validee,
      motif: 'Certificat médical',
    ),
    // ---- Missions ----
    RequestItem(
      kind: RequestKind.mission,
      title: 'Mission à Errachidia',
      lieu: 'Errachidia',
      objet: 'Mission de représentation',
      dateDebut: DateTime(2026, 7, 7),
      dateFin: DateTime(2026, 7, 8),
      transport: 'Voiture service',
      status: RequestStatus.validee,
      affectation: 'Affectée',
    ),
    RequestItem(
      kind: RequestKind.mission,
      title: 'Mission à Errachidia',
      lieu: 'Errachidia',
      objet: 'Mission de sensibilisation',
      dateDebut: DateTime(2026, 6, 23),
      dateFin: DateTime(2026, 6, 24),
      transport: 'Véhicule personnel',
      status: RequestStatus.enAttente,
    ),
    RequestItem(
      kind: RequestKind.mission,
      title: 'Mission à Errachidia-Goulmima',
      lieu: 'Errachidia-Goulmima',
      objet: 'Une réunion',
      dateDebut: DateTime(2026, 6, 2),
      dateFin: DateTime(2026, 6, 3),
      transport: 'Véhicule personnel',
      status: RequestStatus.validee,
    ),
  ]);

  // Envoie une demande de congé.
  // "Future" + "await" = on attend la réponse du serveur (ici simulée).
  static Future<void> submitLeave(CongeRequest request) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _add(RequestItem(
      kind: RequestKind.conge,
      title: 'Congé ${request.type.toLowerCase()}',
      type: request.type,
      remplacant: request.remplacant,
      motif: request.motif,
      dateDebut: request.dateDebut,
      dateFin: request.dateFin,
      status: RequestStatus.enAttente,
    ));
  }

  // Envoie une demande de mission.
  static Future<void> submitMission(MissionRequest request) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _add(RequestItem(
      kind: RequestKind.mission,
      title: 'Mission à ${request.trajet}',
      lieu: request.trajet,
      objet: request.objet,
      transport: request.transport,
      dateDebut: request.dateAller,
      dateFin: request.dateRetour,
      status: RequestStatus.enAttente,
    ));
  }

  // Ajoute la demande en haut de la liste, avec le statut "En attente".
  static void _add(RequestItem item) {
    requests.value = [item, ...requests.value];
  }
}