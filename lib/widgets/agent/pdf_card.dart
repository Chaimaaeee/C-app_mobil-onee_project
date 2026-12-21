import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart';
import '../../services/auth_service.dart';
import '../../models/request_item.dart';
import '../agent/app_card.dart';

// Widget : la partie "Document PDF" de l'écran de détail.
// - demande validée  -> boutons "Voir" et "Télécharger"
// - sinon            -> un message qui explique pourquoi il n'y a pas de PDF
class PdfCard extends StatelessWidget {
  final RequestItem item;

  const PdfCard({super.key, required this.item});

  Future<void> _open(BuildContext context, {bool share = false}) async {
    try {
      final token = AuthService.token;
      final response = await http
          .get(
            Uri.parse('${AuthService.baseUrl}/demandes/${item.id}/pdf'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 30));
      if (token != AuthService.token || !context.mounted) return;
      if (response.statusCode != 200 ||
          response.headers['content-type']?.startsWith('application/pdf') !=
              true) {
        throw Exception('PDF indisponible');
      }
      final name = 'demande-${item.id}.pdf';
      if (share) {
        await Printing.sharePdf(bytes: response.bodyBytes, filename: name);
      } else {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: Text(name)),
              body: PdfPreview(
                build: (_) => response.bodyBytes,
                canChangePageFormat: false,
                canChangeOrientation: false,
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLeave = item.kind == RequestKind.conge;
    final name = isLeave ? 'Congé validé' : 'Mission validée';

    // Message affiché quand le PDF n'est pas disponible.
    final message = item.status == RequestStatus.refusee
        ? 'Demande refusée : aucun PDF n\'est disponible.'
        : item.awaitingSmc
            ? 'Le PDF sera disponible après la validation du SMC.'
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
                child: Icon(
                  Icons.picture_as_pdf_outlined,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: colors.onSurface,
                    ),
                  ),
                  Text(
                    'Document PDF',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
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
                    onPressed: () => _open(context),
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Voir'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _open(context, share: true),
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Partager'),
                  ),
                ),
              ],
            )
          else
            Text(
              message,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
