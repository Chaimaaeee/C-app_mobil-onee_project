// Les trois types de notification.
enum NotificationType { validee, refusee, recue }

// Modèle : une notification.
class AppNotification {
  final int id;
  final int? demandeId;
  final NotificationType type;
  final String title;
  final String? demandeType;
  final String message;
  final DateTime date;
  final bool read; // true = déjà lue

  const AppNotification({
    required this.id,
    this.demandeId,
    required this.type,
    required this.title,
    this.demandeType,
    required this.message,
    required this.date,
    this.read = false,
  });

  // Copie de la notification avec "read" modifié.
  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      demandeId: demandeId,
      type: type,
      title: title,
      demandeType: demandeType,
      message: message,
      date: date,
      read: read ?? this.read,
    );
  }
}