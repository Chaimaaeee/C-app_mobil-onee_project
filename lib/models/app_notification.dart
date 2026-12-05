// Les trois types de notification.
enum NotificationType { validee, refusee, recue }

// Modèle : une notification.
class AppNotification {
  final int id;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime date;
  final bool read; // true = déjà lue

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.date,
    this.read = false,
  });

  // Copie de la notification avec "read" modifié.
  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      date: date,
      read: read ?? this.read,
    );
  }
}