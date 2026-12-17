import 'package:flutter/material.dart';
import '../models/conge_request.dart';
import '../models/mission_request.dart';
import '../models/request_item.dart';
import 'api.dart';

class RequestService {
  static final requests = ValueNotifier<List<RequestItem>>([]);
  static RequestItem parse(Map<String, dynamic> row) {
    final leave = row['type_demande'] == 'conge';
    final info = row[leave ? 'conge' : 'mission'];
    final r = info['remplacant'];
    return RequestItem(
      id: row["id"],
      kind: leave ? RequestKind.conge : RequestKind.mission,
      title: leave
          ? "Congé ${info['type_conge']}"
          : "Mission à ${info['ville_destination']}",
      dateDebut: Api.day(info[leave ? 'date_debut' : 'date_aller']),
      dateFin: Api.day(
        info[leave ? 'date_fin' : 'date_retour'] ?? info['date_aller'],
      ),
      status: switch (row['statut_demande']) {
        'validee' => RequestStatus.validee,
        'refusee' => RequestStatus.refusee,
        _ => RequestStatus.enAttente,
      },
      type: info['type_conge'],
      remplacant: r == null ? null : "${r['prenom']} ${r['nom']}",
      motif: row['motif_refus'] ?? info['motif'] ?? info['observations'],
      villeDepart: info['ville_depart'],
      villeDestination: info['ville_destination'],
      objet: info['objet_mission'],
      transport: info['type_transport'],
      affectation: switch (info['statut_affectation']) {
        'affectee' => "Affectée · ${info['vehicule']?['matricule'] ?? ''}",
        'refusee' => "Refusée · ${info['motif_affectation'] ?? ''}",
        _ => null,
      },
    );
  }

  static Future<void> refresh() async {
    requests.value = (await Api.list('/demandes')).map(parse).toList();
  }

  static Future<void> _submit(String type, Map<String, dynamic> body) async {
    final row = (await Api.call(
      '/demandes/$type',
      method: 'POST',
      body: body,
    ))['data'];
    requests.value = [parse(row), ...requests.value];
  }

  static Future<void> submitLeave(CongeRequest r) => _submit('conge', {
    'type_conge': r.type,
    'date_debut': Api.date(r.dateDebut),
    'date_fin': Api.date(r.dateFin),
    'nbr_de_jours': r.nbJours,
    'motif': r.motif,
    'remplacant_matricule': r.remplacant,
  });
  static Future<void> submitMission(MissionRequest r) => _submit('mission', {
    'objet_mission': r.objet,
    'ville_depart': r.villeDepart,
    'ville_destination': r.villeDestination,
    'date_aller': Api.date(r.dateAller),
    'date_retour': Api.date(r.dateRetour),
    'observations': r.description,
    'type_transport': r.transport,
  });
}
