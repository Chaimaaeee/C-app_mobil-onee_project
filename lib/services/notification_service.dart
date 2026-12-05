import 'package:flutter/material.dart';

import '../models/app_notification.dart';

// Service : gère les notifications de l'agent.
// Pour l'instant elles sont en mémoire (données de test).
class NotificationService {
  // La liste des notifications. Les pages qui l'écoutent se mettent à jour
  // toutes seules quand elle change.
  static final ValueNotifier<List<AppNotification>> notifications =
      ValueNotifier<List<AppNotification>>([
    AppNotification(
      id: 1,
      type: NotificationType.validee,
      title: 'Mission validée',
      message: 'Votre mission à Errachidia a été validée.',
      date: DateTime(2026, 12, 3),
    ),
    AppNotification(
      id: 2,
      type: NotificationType.refusee,
      title: 'Congé refusé',
      message: 'Votre demande de congé exceptionnel a été refusée.',
      date: DateTime(2026, 12, 1),
    ),
    AppNotification(
      id: 3,
      type: NotificationType.recue,
      title: 'Demande reçue',
      message: 'Votre demande de congé annuel est en attente.',
      date: DateTime(2026, 11, 28),
      read: true,
    ),
     AppNotification(
      id: 3,
      type: NotificationType.recue,
      title: 'Demande reçue',
      message: 'Votre demande de congé annuel est en attente.',
      date: DateTime(2026, 11, 28),
      read: true,
    ),
  ]);

  // Nombre de notifications non lues.
  static int get unreadCount =>
      notifications.value.where((n) => !n.read).length;

  // Marque une notification comme lue.
  static void markAsRead(int id) {
    notifications.value = [
      for (final n in notifications.value)
        if (n.id == id) n.copyWith(read: true) else n,
    ];
  }

  // Marque toutes les notifications comme lues.
  static void markAllAsRead() {
    notifications.value = [
      for (final n in notifications.value) n.copyWith(read: true),
    ];
  }
}