import 'package:flutter/material.dart';

import 'info_grid.dart';
import 'status_color.dart';

// Une partie de la fenêtre de détail (ex : "Informations sur l'agent").
class DetailSection {
  final String title;
  final List<InfoItem> items;

  const DetailSection(this.title, this.items);
}

// Fenêtre de détail d'une demande (congé ou mission).
// Si la demande est en attente : boutons Refuser et Valider.
// Sinon : un bouton Fermer.
Future<void> showRequestDetail(
  BuildContext context, {
  required String title,
  required List<DetailSection> sections,
  required String descriptionTitle,
  required String description,
  String? motifRefus,
  required bool pending,
  required VoidCallback onValidate,
  required VoidCallback onRefuse,
}) {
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
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.88,
        ),
        child: _DetailSheet(
          title: title,
          sections: sections,
          descriptionTitle: descriptionTitle,
          description: description,
          motifRefus: motifRefus,
          pending: pending,
          onValidate: () {
            Navigator.pop(ctx);
            onValidate();
          },
          onRefuse: () {
            Navigator.pop(ctx);
            onRefuse();
          },
        ),
      );
    },
  );
}

class _DetailSheet extends StatelessWidget {
  final String title;
  final List<DetailSection> sections;
  final String descriptionTitle;
  final String description;
  final String? motifRefus;
  final bool pending;
  final VoidCallback onValidate;
  final VoidCallback onRefuse;

  const _DetailSheet({
    required this.title,
    required this.sections,
    required this.descriptionTitle,
    required this.description,
    required this.motifRefus,
    required this.pending,
    required this.onValidate,
    required this.onRefuse,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final forme = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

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

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: c.onSurface,
                ),
              ),
            ),
          ),
          Divider(height: 1, color: c.outline),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in sections) ...[
                    titre(s.title),
                    InfoGrid(items: s.items, withBackground: false),
                    const SizedBox(height: 18),
                  ],
                  titre(descriptionTitle),
                  Text(
                    description,
                    style: TextStyle(fontSize: 13.5, height: 1.45, color: c.onSurface),
                  ),
                  if (motifRefus != null) ...[
                    const SizedBox(height: 18),
                    titre('Motif du refus'),
                    Text(
                      motifRefus!,
                      style: TextStyle(fontSize: 13.5, height: 1.45, color: c.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Divider(height: 1, color: c.outline),
          Padding(
            padding: const EdgeInsets.all(16),
            child: pending
                ? Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: c.error,
                            side: BorderSide(color: c.error, width: 1.5),
                            minimumSize: const Size.fromHeight(46),
                            shape: forme,
                          ),
                          onPressed: onRefuse,
                          child: const Text('Refuser'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: validateColor(context),
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(46),
                            shape: forme,
                          ),
                          onPressed: onValidate,
                          child: const Text('Valider'),
                        ),
                      ),
                    ],
                  )
                : OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.onSurface,
                      side: BorderSide(color: c.outline),
                      minimumSize: const Size.fromHeight(46),
                      shape: forme,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fermer'),
                  ),
          ),
        ],
      ),
    );
  }
}