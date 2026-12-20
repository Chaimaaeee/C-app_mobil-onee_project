import '../../utils/manager_format.dart';

// Statut d'une demande de mission vue par le SMC.
enum SmcMissionStatus { enAttente, affectee, refusee }

// Filtres de la page : Toutes, En attente, Affectées.
enum SmcMissionFilter { toutes, enAttente, affectees, refusees }

extension SmcMissionStatusText on SmcMissionStatus {
  String get label {
    switch (this) {
      case SmcMissionStatus.enAttente:
        return 'En attente';
      case SmcMissionStatus.affectee:
        return 'Validée';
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
        return 'Validées';
      case SmcMissionFilter.refusees:
        return 'Refusées';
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
      case SmcMissionFilter.refusees:
        return s == SmcMissionStatus.refusee;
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
  final String? groupeId;
  final String? vehicleLabel;
  final DateTime? affectationDebut;
  final DateTime? affectationFin;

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
    this.groupeId,
    this.vehicleLabel,
    this.affectationDebut,
    this.affectationFin,
  });

  String get initials => initialsOf(agentName);

  SmcMissionRequest copyWith({SmcMissionStatus? status, String? motifRefus, String? groupeId, String? vehicleLabel, DateTime? affectationDebut, DateTime? affectationFin}) {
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
      groupeId: groupeId ?? this.groupeId,
      vehicleLabel: vehicleLabel ?? this.vehicleLabel,
      affectationDebut: affectationDebut ?? this.affectationDebut,
      affectationFin: affectationFin ?? this.affectationFin,
    );
  }
}