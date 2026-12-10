// Statut d'une demande vue par le responsable.
// (Dans son propre fichier : les congés et les missions l'importent tous les deux.)
enum ManagerRequestStatus {
  enAttente,
  validee,
  refusee,
}

// Filtres de la liste : Toutes, En attente, Validées, Refusées.
enum ManagerRequestFilter { toutes, enAttente, validees, refusees }

extension ManagerRequestStatusText on ManagerRequestStatus {
  String get label {
    switch (this) {
      case ManagerRequestStatus.enAttente:
        return 'En attente';
      case ManagerRequestStatus.validee:
        return 'Validée';
      case ManagerRequestStatus.refusee:
        return 'Refusée';
    }
  }
}

extension ManagerRequestFilterText on ManagerRequestFilter {
  String get label {
    switch (this) {
      case ManagerRequestFilter.toutes:
        return 'Toutes';
      case ManagerRequestFilter.enAttente:
        return 'En attente';
      case ManagerRequestFilter.validees:
        return 'Validées';
      case ManagerRequestFilter.refusees:
        return 'Refusées';
    }
  }

  // Vrai si une demande avec ce statut doit apparaître avec ce filtre.
  bool accepts(ManagerRequestStatus s) {
    switch (this) {
      case ManagerRequestFilter.toutes:
        return true;
      case ManagerRequestFilter.enAttente:
        return s == ManagerRequestStatus.enAttente;
      case ManagerRequestFilter.validees:
        return s == ManagerRequestStatus.validee;
      case ManagerRequestFilter.refusees:
        return s == ManagerRequestStatus.refusee;
    }
  }
}