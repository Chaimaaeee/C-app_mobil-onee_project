import 'package:flutter/material.dart';

import '../../models/manager/manager_request_status.dart';
import 'status_color.dart';

// Widget : petit badge du statut (En attente, Validée, Refusée).
class DecisionBadge extends StatelessWidget {
  final ManagerRequestStatus status;

  const DecisionBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final style = statusStyle(context, status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: style.fond,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: style.texte,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}