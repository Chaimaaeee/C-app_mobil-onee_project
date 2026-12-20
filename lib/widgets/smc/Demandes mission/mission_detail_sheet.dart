import 'package:flutter/material.dart';

import '../../../models/smc/smc_mission_request.dart';
import '../../../utils/manager_format.dart';
import 'mission_status_pill.dart';
import '../../manager/info_grid.dart';

// Fenêtre de détail d'une mission (bas de l'écran).
Future<void> showMissionDetail(BuildContext context, SmcMissionRequest m) {
  final c = Theme.of(context).colorScheme;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: c.surface,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      Widget titre(String texte) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              texte.toUpperCase(),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: c.primary,
              ),
            ),
          );

      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Mission — ${m.agentName}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: c.onSurface,
                        ),
                      ),
                    ),
                    MissionStatusPill(status: m.status),
                  ],
                ),
                const SizedBox(height: 16),
                titre('Détails de la mission'),
                InfoGrid(withBackground: false, items: [
                  InfoItem('Employé', m.agentName),
                  InfoItem('Matricule', m.matricule),
                  InfoItem('Objet', m.objet),
                  InfoItem('Trajet', m.trajet),
                  InfoItem('Date aller', fmtDate(m.dateAller)),
                  InfoItem('Date retour', fmtDate(m.dateRetour)),
                  if (m.vehicleLabel != null) InfoItem('Véhicule', m.vehicleLabel!),
                  if (m.affectationDebut != null) InfoItem('Départ affecté', fmtDate(m.affectationDebut!)),
                  if (m.affectationFin != null) InfoItem('Retour affecté', fmtDate(m.affectationFin!)),
                  if (m.groupeId != null) InfoItem('Type', 'Mission regroupée'),
                ]),
                const SizedBox(height: 18),
                titre('Observations'),
                Text(
                  m.observations,
                  style: TextStyle(fontSize: 13.5, height: 1.45, color: c.onSurface),
                ),
                if (m.motifRefus != null) ...[
                  const SizedBox(height: 18),
                  titre('Motif du refus'),
                  Text(
                    m.motifRefus!,
                    style: TextStyle(fontSize: 13.5, height: 1.45, color: c.error),
                  ),
                ],
                const SizedBox(height: 20),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.onSurface,
                    side: BorderSide(color: c.outline),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Fermer'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}