import 'package:flutter/material.dart';

import '../../services/smc/assignement_service.dart';
import '../../widgets/smc/affectation/assignment_card.dart';

// Page "Affectations" : la liste de tous les véhicules assignés aux employés.
class SmcAssignmentsScreen extends StatelessWidget {
  const SmcAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: AssignmentService.instance,
      builder: (context, _) {
        final liste = AssignmentService.instance.assignmentsSorted;

        if (liste.isEmpty) {
          return Center(
            child: Text(
              'Aucune affectation',
              style: TextStyle(color: c.onSurfaceVariant),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Véhicules assignés aux employés',
              style: TextStyle(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            for (final a in liste) ...[
              AssignmentCard(assignment: a),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}