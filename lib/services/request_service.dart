
import 'package:flutter/material.dart';

import '../../models/conge_request.dart';
import '../../models/mission_request.dart';
import '../../models/request_item.dart';


class RequestService {
  static final ValueNotifier<List<RequestItem>> requests =
      ValueNotifier<List<RequestItem>>([

    // ---------------- CONGÉS ----------------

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

    // ---------------- MISSIONS ----------------

    RequestItem(
      kind: RequestKind.mission,
      title: 'Mission à Errachidia',
      villeDepart: 'Nador',
      villeDestination: 'Errachidia',
      objet: 'Mission de représentation',
      dateDebut: DateTime(2026, 7, 7),
      dateFin: DateTime(2026, 7, 8),
      transport: 'Véhicule de service',
      status: RequestStatus.validee,
      affectation: 'Affectée',
    ),

    RequestItem(
      kind: RequestKind.mission,
      title: 'Mission à Errachidia',
      villeDepart: 'Nador',
      villeDestination: 'Errachidia',
      objet: 'Mission de sensibilisation',
      dateDebut: DateTime(2026, 6, 23),
      dateFin: DateTime(2026, 6, 24),
      transport: 'Véhicule personnel',
      status: RequestStatus.enAttente,
    ),

    RequestItem(
      kind: RequestKind.mission,
      title: 'Mission à Goulmima',
      villeDepart: 'Errachidia',
      villeDestination: 'Goulmima',
      objet: 'Une réunion',
      dateDebut: DateTime(2026, 6, 2),
      dateFin: DateTime(2026, 6, 3),
      transport: 'Véhicule personnel',
      status: RequestStatus.validee,
    ),
  ]);

  // ---------------- ENVOI D'UN CONGÉ ----------------

  static Future<void> submitLeave(CongeRequest request) async {
    await Future.delayed(const Duration(milliseconds: 500));

    _add(
      RequestItem(
        kind: RequestKind.conge,
        title: 'Congé ${request.type.toLowerCase()}',
        type: request.type,
        remplacant: request.remplacant,
        motif: request.motif,
        dateDebut: request.dateDebut,
        dateFin: request.dateFin,
        status: RequestStatus.enAttente,
      ),
    );
  }

  // ---------------- ENVOI D'UNE MISSION ----------------

  static Future<void> submitMission(MissionRequest request) async {
    await Future.delayed(const Duration(milliseconds: 500));

    _add(
      RequestItem(
        kind: RequestKind.mission,
        title: 'Mission à ${request.villeDestination}',
        villeDepart: request.villeDepart,
        villeDestination: request.villeDestination,
        objet: request.objet,
        dateDebut: request.dateAller,
        dateFin: request.dateRetour,
        transport: request.transport,
        status: RequestStatus.enAttente,
      ),
    );
  }

  // ---------------- AJOUT D'UNE DEMANDE ----------------

  // Ajoute la nouvelle demande en haut de la liste.
  static void _add(RequestItem item) {
    requests.value = [
      item,
      ...requests.value,
    ];
  }
}
