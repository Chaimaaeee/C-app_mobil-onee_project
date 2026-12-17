import 'package:flutter/material.dart';

import '../../../models/smc/vehicule.dart';
import '../../../services/smc/vehicule_service.dart';
import '../smc_dialog_title.dart';
import '../smc_field_decoration.dart';

// Formulaire "Ajouter un véhicule" (ou "Modifier le véhicule").
// Renvoie true si le véhicule a été enregistré.
// Les règles de validation viennent de VehicleService : ce fichier ne fait que
// l'affichage.
Future<bool> showVehicleForm(BuildContext context, {Vehicle? vehicle}) async {
  final resultat = await showDialog<bool>(
    context: context,
    builder: (_) => _VehicleFormDialog(vehicle: vehicle),
  );
  return resultat ?? false;
}

class _VehicleFormDialog extends StatefulWidget {
  final Vehicle? vehicle;

  const _VehicleFormDialog({this.vehicle});

  @override
  State<_VehicleFormDialog> createState() => _VehicleFormDialogState();
}

class _VehicleFormDialogState extends State<_VehicleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _matricule;
  late final TextEditingController _marque;
  late final TextEditingController _modele;
  late VehicleStatus _situation;

  bool get _modification => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _matricule = TextEditingController(text: v?.matricule ?? '');
    _marque = TextEditingController(text: v?.marque ?? '');
    _modele = TextEditingController(text: v?.modele ?? '');
    _situation = v?.situation ?? VehicleStatus.disponible;
  }

  @override
  void dispose() {
    _matricule.dispose();
    _marque.dispose();
    _modele.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await VehicleService.instance.save(
        widget.vehicle,
        matricule: _matricule.text,
        marque: _marque.text,
        modele: _modele.text,
        situation: _situation,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
      return;
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      title: SmcDialogTitle(
        _modification ? 'Modifier le véhicule' : 'Ajouter un véhicule',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _matricule,
                autofocus: true,
                decoration: smcFieldDecoration(
                  context,
                  label: 'Matricule *',
                  hint: 'Ex : 12345-A-1',
                ),
                validator: (v) => VehicleService.instance.validateMatricule(
                  v,
                  excludeId: widget.vehicle?.id,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _marque,
                textCapitalization: TextCapitalization.words,
                decoration: smcFieldDecoration(
                  context,
                  label: 'Marque *',
                  hint: 'Ex : Renault',
                ),
                validator: VehicleService.instance.validateMarque,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _modele,
                textCapitalization: TextCapitalization.words,
                decoration: smcFieldDecoration(
                  context,
                  label: 'Modèle',
                  hint: 'Ex : Clio',
                ),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<VehicleStatus>(
                value: _situation,
                isExpanded: true,
                dropdownColor: c.surface,
                decoration: smcFieldDecoration(context, label: 'Situation *'),
                items: [
                  for (final s in VehicleStatus.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (s) {
                  if (s != null) setState(() => _situation = s);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Annuler', style: TextStyle(color: c.onSurfaceVariant)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: c.primary,
            foregroundColor: c.onPrimary,
          ),
          onPressed: _enregistrer,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
