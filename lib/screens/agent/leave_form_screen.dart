import 'package:flutter/material.dart';

import '../../models/conge_request.dart';
import '../../services/agent_service.dart';
import '../../services/request_service.dart';
import '../../widgets/agent/agent_info_card.dart';
import '../../widgets/agent/date_field.dart';
import '../../widgets/agent/field_decoration.dart';

const _gap = SizedBox(height: 12);

// Formulaire de demande de congé.
class LeaveFormScreen extends StatefulWidget {
  const LeaveFormScreen({super.key});

  @override
  State<LeaveFormScreen> createState() => _LeaveFormScreenState();
}

class _LeaveFormScreenState extends State<LeaveFormScreen> {
  // La clé du formulaire sert à vérifier tous les champs d'un coup.
  final _formKey = GlobalKey<FormState>();
  int? _remplacantId;
  List<Map<String, dynamic>> _remplacants = [];
  bool _loadingRemplacants = true;
  bool _remplacantsError = false;
  final _motifController = TextEditingController();

  String? _type;
  DateTime? _debut;
  DateTime? _fin;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadRemplacants();
  }

  Future<void> _loadRemplacants() async {
    setState(() {
      _loadingRemplacants = true;
      _remplacantsError = false;
    });
    try {
      final rows = await RequestService.remplacants();
      if (!mounted) return;
      setState(() {
        _remplacants = rows;
        _loadingRemplacants = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingRemplacants = false;
        _remplacantsError = true;
      });
    }
  }

  @override
  void dispose() {
    _motifController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final request = CongeRequest(
      type: _type!,
      remplacantId: _remplacantId,
      dateDebut: _debut!,
      dateFin: _fin!,
      motif: _motifController.text.trim(),
    );

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _sending = true);
    try {
      await RequestService.submitLeave(request);
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        messenger.showSnackBar(SnackBar(content: Text(e.toString())));
      }
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Demande envoyée (en attente).')),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final datesOk = _debut != null && _fin != null && !_fin!.isBefore(_debut!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Demande de congé'),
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

              // Type de congé (liste déroulante).
              DropdownButtonFormField<String>(
                decoration: fieldDecoration(label: 'Type de congé *'),
                items: [
                  for (final t in leaveTypes)
                    DropdownMenuItem(value: t, child: Text(t)),
                ],
                onChanged: (value) => setState(() => _type = value),
                validator: (v) =>
                    v == null ? 'Choisissez un type de congé' : null,
              ),
              _gap,

              DropdownButtonFormField<int>(
                isExpanded: true,
                decoration: fieldDecoration(
                  label: 'Nom du remplaçant',
                  hint: _loadingRemplacants ? 'Chargement...' : 'Sélectionner un collègue',
                ),
                items: [
                  const DropdownMenuItem(value: 0, child: Text('Aucun remplaçant')),
                  for (final a in _remplacants)
                    DropdownMenuItem<int>(
                      value: a['id'] as int,
                      child: Text("${a['prenom']} ${a['nom']}", overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: _loadingRemplacants || _remplacantsError || _sending
                    ? null : (id) => setState(() => _remplacantId = id == 0 ? null : id),
              ),
              if (_remplacantsError)
                TextButton(onPressed: _loadRemplacants, child: const Text('Impossible de charger les collègues. Réessayer')),
              _gap,

              DateField(
                label: 'Date de début *',
                value: _debut,
                onPicked: (d) => setState(() => _debut = d),
              ),
              _gap,

              DateField(
                label: 'Date de fin *',
                value: _fin,
                onPicked: (d) => setState(() => _fin = d),
                validator: (d) {
                  if (d == null) return 'Choisissez une date';
                  if (_debut != null && d.isBefore(_debut!)) {
                    return 'La date de fin précède la date de début';
                  }
                  return null;
                },
              ),

              // Durée calculée automatiquement.
              if (datesOk)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Durée : ${_fin!.difference(_debut!).inDays + 1} jour(s)',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),
              _gap,

              TextFormField(
                controller: _motifController,
                maxLines: 3,
                decoration: fieldDecoration(
                  label: 'Motif (facultatif)',
                  hint: 'Décrivez brièvement le motif',
                ),
              ),
              const SizedBox(height: 20),

              FilledButton(
                onPressed: _sending ? null : _submit,
                child: Text(_sending ? 'Envoi...' : 'Envoyer la demande'),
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
