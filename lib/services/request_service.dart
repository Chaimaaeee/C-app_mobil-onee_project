import 'package:flutter/material.dart';
import '../models/conge_request.dart';
import '../models/mission_request.dart';
import '../models/request_item.dart';
import 'api.dart';

class RequestService {
  static final requests = ValueNotifier<List<RequestItem>>([]);
  static int _version = 0;
  static RequestItem parse(Map<String, dynamic> row) {
    final leave = row['type_demande'] == 'conge';
    final info = row[leave ? 'conge' : 'mission'];
    final r = info['remplacant'];
    final statut = effectiveStatus(row);
    final vehicle = info['vehicule'];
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
      status: statut,
      type: info['type_conge'],
      remplacant: r == null ? null : "${r['prenom']} ${r['nom']}",
      motif: info['motif'] ?? info['observations'],
      motifRefus: row['motif_refus'] ?? info['motif_affectation'],
      villeDepart: info['ville_depart'],
      villeDestination: info['ville_destination'],
      objet: info['objet_mission'],
      transport: info['type_transport'],
      affectation: switch (info['statut_affectation']) {
        'affectee' => "Validée par le SMC · ${vehicle?['matricule'] ?? ''} ${vehicle?['marque'] ?? ''}"
            "${info['affectation_debut'] == null ? '' : ' · Du ${info['affectation_debut']} au ${info['affectation_fin']}'}",
        'refusee' => "Refusée · ${info['motif_affectation'] ?? ''}",
        _ => !leave && info['type_transport'] == 'Véhicule de service' && row['statut_demande'] == 'validee'
            ? 'En attente de traitement SMC' : null,
      },
    );
  }

  // La validation hiérarchique n'est pas la décision finale d'une mission avec véhicule.
  static RequestStatus effectiveStatus(Map<String, dynamic> row) {
    if (row['statut_effectif'] == 'refusee') return RequestStatus.refusee;
    if (row['statut_effectif'] == 'validee') return RequestStatus.validee;
    if (row['statut_effectif'] == 'en_attente') return RequestStatus.enAttente;
    if (row['statut_demande'] == 'refusee') return RequestStatus.refusee;
    final mission = row['mission'];
    if (mission != null && mission['type_transport'] == 'Véhicule de service') {
      if (mission['statut_affectation'] == 'refusee') return RequestStatus.refusee;
      if (row['statut_demande'] == 'validee' && mission['statut_affectation'] != 'affectee') {
        return RequestStatus.enAttente;
      }
    }
    return row['statut_demande'] == 'validee'
        ? RequestStatus.validee : RequestStatus.enAttente;
  }

  static Future<void> refresh() async {
    final version = ++_version;
    final rows = await Api.list('/demandes');
    if (version == _version) requests.value = rows.map(parse).toList();
  }

  static Future<void> _submit(String type, Map<String, dynamic> body) async {
    final row = (await Api.call(
      '/demandes/$type',
      method: 'POST',
      body: body,
    ))['data'];
    _version++;
    final item = parse(row);
    requests.value = [item, ...requests.value.where((r) => r.id != item.id)];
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
