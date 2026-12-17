import '../../utils/manager_format.dart';

// Statut d'une demande de mission vue par le SMC.
enum SmcMissionStatus { enAttente, affectee, refusee }

// Filtres de la page : Toutes, En attente, Affectées.
enum SmcMissionFilter { toutes, enAttente, affectees }

extension SmcMissionStatusText on SmcMissionStatus {
  String get label {
    switch (this) {
      case SmcMissionStatus.enAttente:
        return 'En attente';
      case SmcMissionStatus.affectee:
        return 'Affectée';
      case SmcMissionStatus.refusee:
        return 'Refusée';
    }
  }
}

extension SmcMissionFilterText on SmcMissionFilter {
  String get label {
    switch (this) {
      case SmcMissionFilter.toutes:
        return 'Toutes';
      case SmcMissionFilter.enAttente:
        return 'En attente';
      case SmcMissionFilter.affectees:
        return 'Affectées';
    }
  }

  bool accepts(SmcMissionStatus s) {
    switch (this) {
      case SmcMissionFilter.toutes:
        return true;
      case SmcMissionFilter.enAttente:
        return s == SmcMissionStatus.enAttente;
      case SmcMissionFilter.affectees:
        return s == SmcMissionStatus.affectee;
    }
  }
}

// Modèle : une mission validée par la hiérarchie, qui a besoin d'un véhicule.
class SmcMissionRequest {
  final int id;
  final String agentName;
  final String matricule; // matricule de l'agent
  final String objet;
  final String trajet;
  final DateTime dateAller;
  final DateTime dateRetour;
  final String observations;
  final SmcMissionStatus status;
  final String? motifRefus;

  const SmcMissionRequest({
    required this.id,
    required this.agentName,
    required this.matricule,
    required this.objet,
    required this.trajet,
    required this.dateAller,
    required this.dateRetour,
    required this.observations,
    this.status = SmcMissionStatus.enAttente,
    this.motifRefus,
  });

  String get initials => initialsOf(agentName);

  SmcMissionRequest copyWith({SmcMissionStatus? status, String? motifRefus}) {
    return SmcMissionRequest(
      id: id,
      agentName: agentName,
      matricule: matricule,
      objet: objet,
      trajet: trajet,
      dateAller: dateAller,
      dateRetour: dateRetour,
      observations: observations,
      status: status ?? this.status,
      motifRefus: motifRefus ?? this.motifRefus,
    );
  }
}