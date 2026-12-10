import 'package:flutter/material.dart';

import 'status_color.dart';

// Widget : les boutons d'une demande.
// En attente : Voir détail, Valider (vert), Refuser (rouge).
// Déjà traitée : seulement Voir détail.
class DecisionButtons extends StatelessWidget {
  final bool pending;
  final VoidCallback onDetail;
  final VoidCallback onValidate;
  final VoidCallback onRefuse;

  const DecisionButtons({
    super.key,
    required this.pending,
    required this.onDetail,
    required this.onValidate,
    required this.onRefuse,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final forme = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    const taille = Size.fromHeight(44);
    const marge = EdgeInsets.symmetric(horizontal: 8);

    final detail = OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.primary,
        side: BorderSide(color: c.primary, width: 1.5),
        minimumSize: taille,
        padding: marge,
        shape: forme,
      ),
      onPressed: onDetail,
      // FittedBox : le texte rétrécit un peu au lieu de déborder.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.visibility_outlined, size: 18),
            SizedBox(width: 6),
            Text('Voir détail', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );

    if (!pending) return Row(children: [Expanded(child: detail)]);

    return Row(
      children: [
        Expanded(flex: 4, child: detail),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: validateColor(context),
              foregroundColor: Colors.white,
              minimumSize: taille,
              padding: marge,
              shape: forme,
            ),
            onPressed: onValidate,
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Valider', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: c.error,
              side: BorderSide(color: c.error, width: 1.5),
              minimumSize: taille,
              padding: marge,
              shape: forme,
            ),
            onPressed: onRefuse,
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Refuser', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ],
    );
  }
}