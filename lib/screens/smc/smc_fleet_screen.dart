import 'package:flutter/material.dart';

import '../../../models/smc/vehicule.dart';
import '../../../services/smc/vehicule_service.dart';
import '../../widgets/smc/smc_confirm_dialog.dart';
import '../../widgets/smc/parc_automobil/smc_search_field.dart';
import '../../widgets/smc/parc_automobil/stat_card.dart';
import '../../widgets/smc/parc_automobil/vehicle_form_dialog.dart';
import '../../widgets/smc/parc_automobil/vehicle_tile.dart';

// Page "Parc automobile" : deux statistiques, la recherche et la liste
// des véhicules. L'écran ne fait que l'affichage : les données et les règles
// viennent de VehicleService.
class SmcFleetScreen extends StatefulWidget {
  const SmcFleetScreen({super.key});

  @override
  State<SmcFleetScreen> createState() => _SmcFleetScreenState();
}

class _SmcFleetScreenState extends State<SmcFleetScreen> {
  String _recherche = ''; // le texte tapé dans la recherche

  void _message(String texte) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _ajouter() async {
    if (await showVehicleForm(context)) _message('Véhicule enregistré.');
  }

  Future<void> _modifier(Vehicle v) async {
    if (await showVehicleForm(context, vehicle: v)) {
      _message('Véhicule modifié.');
    }
  }

  Future<void> _supprimer(Vehicle v) async {
    final ok = await showSmcConfirm(
      context,
      title: 'Supprimer le véhicule ?',
      message: '« ${v.matricule} » sera supprimé.',
      confirmLabel: 'Supprimer',
    );
    if (!ok) return;
    final erreur = await VehicleService.instance.deleteVehicle(v);
    if (!mounted) return;
    _message(erreur ?? 'Véhicule supprimé.');
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    // ListenableBuilder : la page se met à jour toute seule quand le service change.
    return ListenableBuilder(
      listenable: VehicleService.instance,
      builder: (context, _) {
        final service = VehicleService.instance;
        final vehicles = service.searchVehicles(_recherche);
        final n = vehicles.length;

        return Stack(
          children: [
            Column(
              children: [
                // ----- En haut : statistiques et recherche -----
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.local_shipping_outlined,
                              value: service.totalVehicles,
                              label: 'Parc automobile',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icon: Icons.route_outlined,
                              value: service.vehiclesInMission,
                              label: 'Véhicules en mission',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SmcSearchField(
                        hint: 'Rechercher par matricule, marque…',
                        onChanged: (q) => setState(() => _recherche = q),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '$n véhicule${n > 1 ? 's' : ''}',
                          style: TextStyle(color: c.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                // ----- La liste -----
                Expanded(
                  child: vehicles.isEmpty
                      ? Center(
                          child: Text(
                            'Aucun véhicule',
                            style: TextStyle(color: c.onSurfaceVariant),
                          ),
                        )
                      : ListView.separated(
                          // Espace en bas pour que le bouton ne cache pas la liste.
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                          itemCount: n,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) => VehicleTile(
                            vehicle: vehicles[i],
                            onEdit: () => _modifier(vehicles[i]),
                            onDelete: () => _supprimer(vehicles[i]),
                          ),
                        ),
                ),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.extended(
                onPressed: _ajouter,
                backgroundColor: c.primary,
                foregroundColor: c.onPrimary,
                icon: const Icon(Icons.add),
                label: const Text(
                  'Ajouter un véhicule',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
