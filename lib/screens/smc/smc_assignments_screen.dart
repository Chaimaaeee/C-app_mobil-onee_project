import 'package:flutter/material.dart';

import '../../services/smc/assignement_service.dart';
import '../../services/smc/mission_request_service.dart';
import '../../widgets/smc/affectation/assignment_card.dart';

// Consultation uniquement : une carte par agent ayant un véhicule affecté.
class SmcAssignmentsScreen extends StatelessWidget {
  const SmcAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final assignments = AssignmentService.instance;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: assignments,
      builder: (context, _) {
        final rows = assignments.assignmentsSorted;

        return RefreshIndicator(
          onRefresh: () async {
            try {
              await MissionRequestService.instance.refresh();
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              }
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Véhicules assignés aux employés',
                style: TextStyle(
                  fontSize: 14,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'Aucun véhicule affecté',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                ),
              for (final assignment in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AssignmentCard(assignment: assignment),
                ),
            ],
          ),
        );
      },
    );
  }
}
