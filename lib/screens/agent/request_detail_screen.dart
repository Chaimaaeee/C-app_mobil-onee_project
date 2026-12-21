
import 'package:flutter/material.dart';

import '../../models/request_item.dart';
import '../../services/request_service.dart';
import '../../utils/format_utils.dart';
import '../../widgets/agent/app_card.dart';
import '../../widgets/agent/pdf_card.dart';
import '../../widgets/agent/status_badge.dart';
import '../../widgets/agent/details_row.dart';

class RequestDetailScreen extends StatelessWidget {
  final RequestItem item;

  const RequestDetailScreen({
    super.key,
    required this.item,
  });

  String _orDash(String? value) {
    return (value == null || value.trim().isEmpty) ? '—' : value;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<RequestItem>>(
      valueListenable: RequestService.requests,
      builder: (context, items, _) => _buildDetail(
        context, items.where((r) => r.id == item.id).firstOrNull ?? item,
      ),
    );
  }

  Widget _buildDetail(BuildContext context, RequestItem item) {
    final colors = Theme.of(context).colorScheme;
    final isLeave = item.kind == RequestKind.conge;

    final rows = isLeave
        ? [
            DetailRow(
              label: 'Type',
              value: _orDash(item.type),
            ),
            DetailRow(
              label: 'Du',
              value: formatDate(item.dateDebut),
            ),
            DetailRow(
              label: 'Au',
              value: formatDate(item.dateFin),
            ),
            DetailRow(
              label: 'Durée',
              value: '${item.jours} jour(s)',
            ),
            DetailRow(
              label: 'Remplaçant',
              value: _orDash(item.remplacant),
            ),
            DetailRow(
              label: 'Motif',
              value: _orDash(item.motif),
            ),
          ]
        : [
            DetailRow(
              label: 'Ville de départ',
              value: _orDash(item.villeDepart),
            ),
            DetailRow(
              label: 'Ville de destination',
              value: _orDash(item.villeDestination),
            ),
            DetailRow(
              label: 'Objet',
              value: _orDash(item.objet),
            ),
            DetailRow(
              label: 'Date aller',
              value: formatDate(item.dateDebut),
            ),
            DetailRow(
              label: 'Date retour',
              value: formatDate(item.dateFin),
            ),
            DetailRow(
              label: 'Transport',
              value: _orDash(item.transport),
            ),
            DetailRow(
              label: 'Affectation',
              value: _orDash(item.affectation),
            ),
          ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isLeave ? 'Détail du congé' : 'Détail de la mission',
        ),
        scrolledUnderElevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Titre et statut
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  StatusBadge(status: item.status),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 2. Détails de la demande
            AppCard(
              child: Column(
                children: [
                  ...rows,
                  if (item.motifRefus != null) DetailRow(label: 'Motif du refus', value: item.motifRefus!),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 3. Document PDF
            Text(
              'Document',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 8),

            PdfCard(item: item),
          ],
        ),
      ),
    );
  }
}
