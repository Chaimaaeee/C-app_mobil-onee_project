enum ManagerNotificationType {
  nouvelleDemande,
  validation,
  refus,
}

class ManagerNotification {
  final int id;
  final String message;
  final DateTime date;
  final ManagerNotificationType type;
  final int? demandeId;
  final String? demandeType;
  final String? demandeLabel;
  final String? agentName;
  final String? suivi;
  bool isRead;

  ManagerNotification({
    required this.id,
    required this.message,
    required this.date,
    required this.type,
    this.demandeId,
    this.demandeType,
    this.demandeLabel,
    this.agentName,
    this.suivi,
    this.isRead = false,
  });
}
