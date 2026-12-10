import 'package:flutter/material.dart';

import '../../models/division.dart';
import '../../services/structure_service.dart';
import '../../services/user_service.dart';
import '../../widgets/admin/confirm_delete.dart';
import '../../widgets/admin/division_card.dart';
import '../../widgets/admin/structure_mod_del.dart';

// Page "Structure" de l'espace administrateur :
// les divisions et leurs services (ajouter, modifier, supprimer).
class AdminStructureScreen extends StatefulWidget {
  const AdminStructureScreen({super.key});

  @override
  State<AdminStructureScreen> createState() => _AdminStructureScreenState();
}

class _AdminStructureScreenState extends State<AdminStructureScreen> {
  // Les noms des divisions ouvertes (dont on voit les services).
  final Set<String> _open = {};

  @override
  void initState() {
    super.initState();
    // Au départ : ouvertes seulement les divisions qui ont des services.
    for (final d in StructureService.divisions.value) {
      if (d.services.isNotEmpty) _open.add(d.nom);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // "1 utilisateur est rattaché" / "3 utilisateurs sont rattachés".
  String _attached(int n) =>
      n == 1 ? '1 utilisateur est rattaché' : '$n utilisateurs sont rattachés';

  // ---------- Divisions ----------

  Future<void> _addDivision() async {
    final nom = await showDivisionSheet(context);
    if (nom == null || !mounted) return;
    StructureService.addDivision(nom);
    _message('Division ajoutée.');
  }

  Future<void> _editDivision(Division d) async {
    final nom = await showDivisionSheet(context, initialName: d.nom);
    if (nom == null || nom == d.nom || !mounted) return;
    StructureService.renameDivision(d.nom, nom);
    setState(() {
      // La division garde son état ouvert / fermé malgré le nouveau nom.
      if (_open.remove(d.nom)) _open.add(nom);
    });
    _message('Division modifiée.');
  }

  Future<void> _deleteDivision(Division d) async {
    // Règle 1 : on ne supprime pas une division qui contient des services.
    if (d.services.isNotEmpty) {
      _message('Impossible : cette division contient des services.');
      return;
    }
    // Règle 2 : ni une division où des utilisateurs sont rattachés.
    final n = UserService.countInDivision(d.nom);
    if (n > 0) {
      _message('Impossible : ${_attached(n)} à cette division.');
      return;
    }
    final ok = await confirmDelete(
      context,
      title: 'Supprimer cette division ?',
      message: d.nom,
    );
    if (!ok || !mounted) return;
    StructureService.deleteDivision(d.nom);
    setState(() => _open.remove(d.nom));
    _message('Division supprimée.');
  }

  // ---------- Services ----------

  Future<void> _addService() async {
    final divisions = StructureService.divisions.value;
    if (divisions.isEmpty) {
      _message("Ajoutez d'abord une division.");
      return;
    }
    final r = await showServiceSheet(
      context,
      initialDivision: divisions.first.nom,
    );
    if (r == null || !mounted) return;
    StructureService.addService(r.division, r.nom);
    setState(() => _open.add(r.division)); // on ouvre la division concernée
    _message('Service ajouté.');
  }

  Future<void> _editService(String service) async {
    final actuelle = StructureService.divisionOfService(service) ??
        StructureService.divisions.value.first.nom;
    final r = await showServiceSheet(
      context,
      initialName: service,
      initialDivision: actuelle,
    );
    if (r == null || !mounted) return;
    if (r.nom == service && r.division == actuelle) return; // rien n'a changé
    StructureService.updateService(service, r.nom, r.division);
    setState(() => _open.add(r.division));
    _message('Service modifié.');
  }

  Future<void> _deleteService(String service) async {
    // Règle : on ne supprime pas un service où des utilisateurs sont rattachés.
    final n = UserService.countInService(service);
    if (n > 0) {
      _message('Impossible : ${_attached(n)} à ce service.');
      return;
    }
    final ok = await confirmDelete(
      context,
      title: 'Supprimer ce service ?',
      message: service,
    );
    if (!ok || !mounted) return;
    StructureService.deleteService(service);
    _message('Service supprimé.');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Scaffold transparent : il sert seulement à fixer les deux boutons en bas.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ValueListenableBuilder<List<Division>>(
        valueListenable: StructureService.divisions,
        builder: (context, divisions, _) {
          final n = divisions.length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            children: [
              Text(
                '$n division${n > 1 ? 's' : ''}',
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              if (divisions.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Center(
                    child: Text(
                      'Aucune division pour le moment',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                for (final d in divisions)
                  DivisionCard(
                    division: d,
                    expanded: _open.contains(d.nom),
                    onToggle: () => setState(() {
                      if (!_open.remove(d.nom)) _open.add(d.nom);
                    }),
                    onEdit: () => _editDivision(d),
                    onDelete: () => _deleteDivision(d),
                    onEditService: _editService,
                    onDeleteService: _deleteService,
                  ),
            ],
          );
        },
      ),
      // Les deux boutons restent visibles en bas.
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
                onPressed: _addDivision,
                icon: const Icon(Icons.add),
                label: const Text('Division'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: colors.primary,
                  side: BorderSide(color: colors.primary),
                ),
                onPressed: _addService,
                icon: const Icon(Icons.add),
                label: const Text('Service'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}