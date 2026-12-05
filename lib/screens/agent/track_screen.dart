import 'package:flutter/material.dart';
import '../../models/request_item.dart';
import '../../screens/agent/request_detail_screen.dart';
import '../../services/request_service.dart';
import '../../widgets/agent/request_title.dart';

// Page "Suivi" : la liste des congés ou des missions.
// On touche une demande pour voir son détail et son PDF.
class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  // Quelle liste est affichée : congés ou missions.
  RequestKind _kind = RequestKind.conge;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Le choix Congés / Missions.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Center(
            child: SegmentedButton<RequestKind>(
              segments: const [
                ButtonSegment(
                  value: RequestKind.conge,
                  label: Text('Congés'),
                  icon: Icon(Icons.calendar_today_outlined),
                ),
                ButtonSegment(
                  value: RequestKind.mission,
                  label: Text('Missions'),
                  icon: Icon(Icons.place_outlined),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (selection) =>
                  setState(() => _kind = selection.first),
            ),
          ),
        ),

        // La liste (se met à jour toute seule quand une demande est ajoutée).
        Expanded(
          child: ValueListenableBuilder<List<RequestItem>>(
            valueListenable: RequestService.requests,
            builder: (context, all, _) {
              // On garde seulement les demandes du type choisi.
              final items = all.where((r) => r.kind == _kind).toList();

              if (items.isEmpty) {
                return Center(
                  child: Text('Aucune demande',
                      style: TextStyle(color: colors.onSurfaceVariant)),
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  for (final item in items)
                    RequestTile(
                      item: item,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RequestDetailScreen(item: item),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}