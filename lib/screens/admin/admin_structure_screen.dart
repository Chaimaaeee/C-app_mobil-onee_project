
import 'package:flutter/material.dart';

import '../../models/division.dart';
import '../../services/structure_service.dart';
import '../../widgets/admin/confirm_delete.dart';
import '../../widgets/admin/division_card.dart';
import '../../widgets/admin/structure_mod_del.dart';

class AdminStructureScreen extends StatefulWidget {
  const AdminStructureScreen({super.key});

  @override
  State<AdminStructureScreen> createState() =>
      _AdminStructureScreenState();
}

class _AdminStructureScreenState
    extends State<AdminStructureScreen> {
  final Set<String> _open = {};

  bool _loading = true;
  String? _error;
  bool _operationEnCours = false;

  @override
  void initState() {
    super.initState();
    _loadStructure();
  }

  Future<void> _loadStructure() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await StructureService.loadDivisions();

      if (!mounted) return;

      setState(() {
        for (final d in StructureService.divisions.value) {
          if (d.services.isNotEmpty) {
            _open.add(d.nom);
          }
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _execute(
    Future<void> Function() operation,
    String successMessage,
  ) async {
    if (_operationEnCours) return;

    setState(() => _operationEnCours = true);

    try {
      await operation();

      if (!mounted) return;

      _message(successMessage);
    } catch (e) {
      if (!mounted) return;

      _message(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _operationEnCours = false);
      }
    }
  }

  // ---------- Divisions ----------

  Future<void> _addDivision() async {
    final nom = await showDivisionSheet(context);

    if (nom == null || !mounted) return;

    await _execute(
      () => StructureService.addDivision(nom),
      'Division ajoutée.',
    );
  }

  Future<void> _editDivision(Division d) async {
    final nom = await showDivisionSheet(
      context,
      initialName: d.nom,
    );

    if (nom == null || nom == d.nom || !mounted) return;

    await _execute(() async {
      await StructureService.renameDivision(
        d.id,
        d.nom,
        nom,
      );

      if (!mounted) return;

      setState(() {
        if (_open.remove(d.nom)) {
          _open.add(nom);
        }
      });
    }, 'Division modifiée.');
  }

  Future<void> _deleteDivision(Division d) async {
    final error = StructureService.canDeleteDivision(d.nom);

    if (error != null) {
      _message(error);
      return;
    }

    final ok = await confirmDelete(
      context,
      title: 'Supprimer cette division ?',
      message: d.nom,
    );

    if (!ok || !mounted) return;

    await _execute(() async {
      await StructureService.deleteDivision(d.id, d.nom);

      if (!mounted) return;

      setState(() {
        _open.remove(d.nom);
      });
    }, 'Division supprimée.');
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

    await _execute(() async {
      await StructureService.addService(
        r.division,
        r.nom,
      );

      if (!mounted) return;

      setState(() {
        _open.add(r.division);
      });
    }, 'Service ajouté.');
  }

  Future<void> _editService(ServiceStructure service) async {
  final divisions = StructureService.divisions.value;

  final matching = divisions.where(
    (d) => d.id == service.divisionId,
  );

  if (matching.isEmpty) {
    _message('Division du service introuvable.');
    return;
  }

  final actuelle = matching.first.nom;

  final r = await showServiceSheet(
    context,
    initialName: service.nom,
    initialDivision: actuelle,
  );

  if (r == null || !mounted) return;

  if (r.nom == service.nom && r.division == actuelle) {
    return;
  }

  await _execute(() async {
    await StructureService.updateService(
      service.id,
      service.nom,
      r.nom,
      r.division,
    );

    if (!mounted) return;

    setState(() {
      _open.add(r.division);
    });
  }, 'Service modifié.');
}
  Future<void> _deleteService(ServiceStructure service) async {
    final error = StructureService.canDeleteService(service.nom);

    if (error != null) {
      _message(error);
      return;
    }

    final ok = await confirmDelete(
      context,
      title: 'Supprimer ce service ?',
      message: service.nom,
    );

    if (!ok || !mounted) return;

    await _execute(
      () => StructureService.deleteService(service.id),
      'Service supprimé.',
    );
  }

  // ---------- Interface ----------

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _loadStructure,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              : ValueListenableBuilder<List<Division>>(
                  valueListenable: StructureService.divisions,
                  builder: (context, divisions, _) {
                    final n = divisions.length;

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        16, 14, 16, 16,
                      ),
                      children: [
                        Text(
                          '$n division${n > 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),

                        if (divisions.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: Center(
                              child: Text(
                                'Aucune division pour le moment',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else
                          for (final d in divisions)
                            DivisionCard(
                              key: ValueKey(d.id),
                              division: d,
                              expanded: _open.contains(d.nom),
                              onToggle: () {
                                setState(() {
                                  if (!_open.remove(d.nom)) {
                                    _open.add(d.nom);
                                  }
                                });
                              },
                              onEdit: () => _editDivision(d),
                              onDelete: () => _deleteDivision(d),
                              onEditService: _editService,
                              onDeleteService: _deleteService,
                            ),
                      ],
                    );
                  },
                ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _loading || _error != null ||
                        _operationEnCours
                    ? null
                    : _addDivision,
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
                onPressed: _loading ||
                        _error != null ||
                        _operationEnCours
                    ? null
                    : _addService,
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
