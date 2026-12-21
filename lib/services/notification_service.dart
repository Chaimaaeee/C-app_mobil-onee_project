import 'package:flutter/material.dart';
import '../models/app_notification.dart';
import 'api.dart';

class NotificationService {
  static String? demandeLabel(dynamic demande) {
    if (demande == null) return null;
    if (demande['type_demande'] == 'mission') return 'Mission';
    if (demande['type_demande'] == 'conge') {
      final type = demande['conge']?['type_conge'];
      return type == null ? 'Congé' : 'Congé — $type';
    }
    return null;
  }

  static final notifications = ValueNotifier<List<AppNotification>>([]);
  static int get unreadCount =>
      notifications.value.where((n) => !n.read).length;
  static Future<void> refresh() async {
    notifications.value = (await Api.list('/notifications')).map((row) {
      final message = row['message'].toString().toLowerCase();
      final status = row['type'] ?? (message.contains('refus') ? 'refus' :
          message.contains('validée') || message.contains('affecté') ? 'validation' : 'nouvelle_demande');
      return AppNotification(
        id: row['id'],
        demandeId: row['demande_id'],
        demandeType: demandeLabel(row['demande']),
        message: row['message'],
        date: DateTime.parse(row['date_envoi']).toLocal(),
        read: row['est_lue'],
        type: switch (status) {
          'validation' => NotificationType.validee,
          'refus' => NotificationType.refusee,
          _ => NotificationType.recue,
        },
        title: switch (status) {
          'validation' => 'Demande validée',
          'refus' => 'Demande refusée',
          'soumission' => 'Demande envoyée',
          'nouvelle_demande' => 'Nouvelle demande',
          _ => 'Notification',
        },
      );
    }).toList();
  }

  static Future<void> markAsRead([int? id]) async {
    await Api.call(
      id == null ? '/notifications/tout-lu' : '/notifications/$id/lue',
      method: 'PUT',
    );
    notifications.value = [
      for (final n in notifications.value)
        if (id == null || n.id == id) n.copyWith(read: true) else n,
    ];
  }
}
