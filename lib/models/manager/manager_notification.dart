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
  bool isRead;

  ManagerNotification({
    required this.id,
    required this.message,
    required this.date,
    required this.type,
    this.isRead = false,
  });
}
