import 'package:flutter/material.dart';

import '../../services/agent_service.dart';
import '../../widgets/agent/field_decoration.dart';

// Écran : modifier le téléphone et l'adresse.
// Le nom, le grade et le service sont gérés par l'administrateur.
class EditContactScreen extends StatefulWidget {
  const EditContactScreen({super.key});

  @override
  State<EditContactScreen> createState() => _EditContactScreenState();
}

class _EditContactScreenState extends State<EditContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _telephoneController;
  late final TextEditingController _adresseController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // On remplit les champs avec les valeurs actuelles.
    final agent = AgentService.agent;
    _telephoneController = TextEditingController(text: agent.telephone);
    _adresseController = TextEditingController(text: agent.adresse);
  }

  @override
  void dispose() {
    _telephoneController.dispose();
    _adresseController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      await AgentService.updateContact(
        telephone: _telephoneController.text.trim(),
        adresse: _adresseController.text.trim(),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        messenger.showSnackBar(SnackBar(content: Text(e.toString())));
      }
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Informations mises à jour.')),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le contact'),
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Le nom, le grade et le service sont gérés par l\'administrateur.',
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telephoneController,
                keyboardType: TextInputType.phone,
                decoration: fieldDecoration(label: 'Téléphone *'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Saisissez un numéro de téléphone'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _adresseController,
                decoration: fieldDecoration(label: 'Adresse'),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Enregistrement...' : 'Enregistrer'),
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
