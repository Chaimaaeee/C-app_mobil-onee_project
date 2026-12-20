import 'package:flutter/material.dart';

import '../../../models/smc/smc_mission_request.dart';
import '../../../utils/manager_format.dart';
import '../smc_dialog_title.dart';
import '../../manager/info_grid.dart';
import '../tone_colors.dart';

// Les deux façons d'affecter une mission.
enum MissionType { personnelle, combinee }

// Fenêtre "Choix du type de mission".
// Renvoie le type choisi, ou null si l'utilisateur annule.
// combinable = false : l'option "Regroupement de missions" est grisée.
Future<MissionType?> showMissionTypeDialog(
  BuildContext context,
  SmcMissionRequest mission, {
  required bool combinable,
}) {
  final c = Theme.of(context).colorScheme;

  return showDialog<MissionType>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      title: const SmcDialogTitle('Choix du type de mission'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoGrid(items: [
              InfoItem('Employé', mission.agentName),
              InfoItem('Trajet', mission.trajet),
              InfoItem('Date aller', fmtDate(mission.dateAller)),
              InfoItem('Date retour', fmtDate(mission.dateRetour)),
            ]),
            const SizedBox(height: 14),
            _OptionTile(
              title: 'Mission individuelle',
              subtitle: 'Affecter un véhicule directement à cet employé',
              fond: c.primaryContainer,
              bordure: c.primary,
              texte: c.onPrimaryContainer,
              onTap: () => Navigator.pop(ctx, MissionType.personnelle),
            ),
            const SizedBox(height: 10),
            _OptionTile(
              title: 'Mission combinée',
              subtitle: combinable
                  ? 'Combiner avec d\'autres missions du même trajet et de la même semaine'
                  : 'Aucune autre mission en attente sur ce trajet cette semaine',
              fond: combinable
                  ? toneStyle(ctx, SmcTone.success).fond
                  : c.surface,
              bordure: combinable ? successSolid(ctx) : c.outline,
              texte: combinable
                  ? toneStyle(ctx, SmcTone.success).texte
                  : c.onSurfaceVariant,
              onTap: combinable
                  ? () => Navigator.pop(ctx, MissionType.combinee)
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text('Annuler', style: TextStyle(color: c.onSurfaceVariant)),
        ),
      ],
    ),
  );
}

// Une option cliquable (bloc coloré avec un titre et une explication).
class _OptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color fond;
  final Color bordure;
  final Color texte;
  final VoidCallback? onTap; // null : option désactivée

  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.fond,
    required this.bordure,
    required this.texte,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fond,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: bordure, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: texte,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 12, color: texte)),
            ],
          ),
        ),
      ),
    );
  }
}