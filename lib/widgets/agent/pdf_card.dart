import 'package:flutter/material.dart';
import '../../models/request_item.dart';
import '../agent/app-card.dart';

// Widget : la partie "Document PDF" de l'écran de détail.
// - demande validée  -> boutons "Voir" et "Télécharger"
// - sinon            -> un message qui explique pourquoi il n'y a pas de PDF
class PdfCard extends StatelessWidget {
  final RequestItem item;

  const PdfCard({super.key, required this.item});

  // Pour l'instant les boutons affichent juste un message.
  // Plus tard : ouvrir / télécharger le vrai PDF du serveur.
  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Le PDF sera disponible quand l\'application sera reliée au serveur.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLeave = item.kind == RequestKind.conge;
    final name = isLeave ? 'Décision de congé' : 'Ordre de mission';

    // Message affiché quand le PDF n'est pas disponible.
    final message = item.status == RequestStatus.refusee
        ? 'Demande refusée : aucun PDF n\'est disponible.'
        : 'Le PDF sera disponible une fois la demande validée.';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.picture_as_pdf_outlined,
                    color: colors.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: colors.onSurface)),
                  Text('Document PDF',
                      style: TextStyle(
                          fontSize: 12, color: colors.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (item.hasPdf)
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _soon(context),
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Voir'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _soon(context),
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Télécharger'),
                  ),
                ),
              ],
            )
          else
            Text(message,
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
        ],
      ),
    );
  }
}