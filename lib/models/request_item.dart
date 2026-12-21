enum RequestStatus { enAttente, validee, refusee }

enum RequestKind { conge, mission }

class RequestItem {
  final int? id;
  final RequestKind kind;
  final String title;
  final DateTime dateDebut;
  final DateTime dateFin;
  final RequestStatus status;

  final String? type;
  final String? remplacant;
  final String? motif;
  final String? villeDepart;
  final String? villeDestination;
  final String? lieu;
  final String? objet;
  final String? transport;
  final String? affectation;
  final String? motifRefus;
  final bool awaitingSmc;

  const RequestItem({
    this.id,
    required this.kind,
    required this.title,
    required this.dateDebut,
    required this.dateFin,
    required this.status,
    this.type,
    this.remplacant,
    this.motif,
    this.villeDepart,
    this.villeDestination,
    this.lieu,
    this.objet,
    this.transport,
    this.affectation,
    this.motifRefus,
    this.awaitingSmc = false,
  });

  int get jours => dateFin.difference(dateDebut).inDays + 1;

  bool get hasPdf => id != null && status == RequestStatus.validee && !awaitingSmc;
}
