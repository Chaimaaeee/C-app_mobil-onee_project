
import 'package:flutter/material.dart';

import '../../models/mission_request.dart';
import '../../services/agent_service.dart';
import '../../services/request_service.dart';
import '../../widgets/agent/agent_info_card.dart';
import '../../widgets/agent/date_field.dart';
import '../../widgets/agent/field_decoration.dart';

const _gap = SizedBox(height: 12);

class MissionFormScreen extends StatefulWidget {
  const MissionFormScreen({super.key});

  @override
  State<MissionFormScreen> createState() => _MissionFormScreenState();
}

class _MissionFormScreenState extends State<MissionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _villeDepartController = TextEditingController();
  final _villeDestinationController = TextEditingController();
  final _objetController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _transport;
  DateTime? _aller;
  DateTime? _retour;
  bool _sending = false;

  @override
  void dispose() {
    _villeDepartController.dispose();
    _villeDestinationController.dispose();
    _objetController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _required(String? value, String message) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final request = MissionRequest(
      villeDepart: _villeDepartController.text.trim(),
      villeDestination: _villeDestinationController.text.trim(),
      objet: _objetController.text.trim(),
      dateAller: _aller!,
      dateRetour: _retour!,
      transport: _transport!,
      description: _descriptionController.text.trim(),
    );

    setState(() => _sending = true);

    try {
      await RequestService.submitMission(request);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demande envoyée (en attente).'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l’envoi : $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ordre de mission'),
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AgentInfoCard(agent: AgentService.agent),
              _gap,

              // Ville de départ
              TextFormField(
                controller: _villeDepartController,
                decoration: fieldDecoration(
                  label: 'Ville de départ *',
                  hint: 'Ex : Nador',
                ),
                validator: (v) =>
                    _required(v, 'Indiquez la ville de départ'),
              ),
              _gap,

              // Ville de destination
              TextFormField(
                controller: _villeDestinationController,
                decoration: fieldDecoration(
                  label: 'Ville de destination *',
                  hint: 'Ex : Errachidia',
                ),
                validator: (v) =>
                    _required(v, 'Indiquez la ville de destination'),
              ),
              _gap,

              TextFormField(
                controller: _objetController,
                decoration: fieldDecoration(
                  label: 'Objet de la mission *',
                  hint: 'Ex : réunion technique',
                ),
                validator: (v) =>
                    _required(v, 'Indiquez l\'objet de la mission'),
              ),
              _gap,

              DateField(
                label: 'Date aller *',
                value: _aller,
                onPicked: (d) => setState(() => _aller = d),
              ),
              _gap,

              DateField(
                label: 'Date retour *',
                value: _retour,
                onPicked: (d) => setState(() => _retour = d),
                validator: (d) {
                  if (d == null) return 'Choisissez une date';
                  if (_aller != null && d.isBefore(_aller!)) {
                    return 'Le retour précède l\'aller';
                  }
                  return null;
                },
              ),
              _gap,

              DropdownButtonFormField<String>(
                decoration: fieldDecoration(
                  label: 'Moyen de transport *',
                ),
                items: [
                  for (final t in transportModes)
                    DropdownMenuItem(
                      value: t,
                      child: Text(t),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _transport = value),
                validator: (v) =>
                    v == null ? 'Choisissez un moyen de transport' : null,
              ),
              _gap,

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: fieldDecoration(
                  label: 'Description (facultatif)',
                  hint: 'Détails sur les activités prévues',
                ),
              ),
              const SizedBox(height: 20),

              FilledButton(
                onPressed: _sending ? null : _submit,
                child: Text(
                  _sending ? 'Envoi...' : 'Envoyer la demande',
                ),
              ),

              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
