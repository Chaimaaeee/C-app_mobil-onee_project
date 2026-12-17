import 'package:flutter/material.dart';

// Widget : la carte d'UNE demande (congé ou mission).
//  - en haut : le nom, le matricule et (facultatif) un élément à droite
//    (ici : l'étiquette du statut)
//  - en dessous : toutes les autres informations ("libellé ... valeur")
// Elle sert pour les congés ET pour les missions : seules les lignes changent.
class RequestInfoCard extends StatelessWidget {
  final String nom;
  final String matricule;
  final Widget? trailing; // ex : l'étiquette du statut, en haut à droite
  final Map<String, String> lines; // libellé -> valeur

  const RequestInfoCard({
    super.key,
    required this.nom,
    required this.matricule,
    required this.lines,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final entries = lines.entries.toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- En-tête : nom, matricule, étiquette ----------
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Matricule $matricule',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 10),

          // ---------- Les lignes d'information ----------
          for (final e in entries) ...[
            Divider(height: 1, color: colors.outline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.key,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      e.value,
                      textAlign: TextAlign.end,
                      style: TextStyle(fontSize: 13, color: colors.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}