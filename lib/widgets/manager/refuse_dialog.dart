import 'package:flutter/material.dart';

// Fenêtre pour refuser une demande : le motif est obligatoire.
// Renvoie le motif saisi, ou null si le responsable annule.
Future<String?> showRefuseDialog(
  BuildContext context, {
  required String agentNom,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _RefuseDialog(agentNom: agentNom),
  );
}

class _RefuseDialog extends StatefulWidget {
  final String agentNom;

  const _RefuseDialog({required this.agentNom});

  @override
  State<_RefuseDialog> createState() => _RefuseDialogState();
}

class _RefuseDialogState extends State<_RefuseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _motif = TextEditingController();

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  void _refuser() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _motif.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    OutlineInputBorder bordure(Color couleur, [double epaisseur = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: couleur, width: epaisseur),
      );
    }

    return AlertDialog(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      title: const Text(
        'Refuser la demande',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Demande de ${widget.agentNom}',
              style: TextStyle(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _motif,
                autofocus: true,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Motif du refus *',
                  hintText: 'Expliquez la raison du refus',
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  hintStyle: TextStyle(color: c.onSurfaceVariant),
                  labelStyle: TextStyle(color: c.onSurfaceVariant),
                  enabledBorder: bordure(c.outline),
                  focusedBorder: bordure(c.primary, 1.5),
                  errorBorder: bordure(c.error),
                  focusedErrorBorder: bordure(c.error, 1.5),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Le motif du refus est obligatoire.'
                    : null,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler', style: TextStyle(color: c.onSurfaceVariant)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: c.error,
            foregroundColor: c.onError,
          ),
          onPressed: _refuser,
          child: const Text('Refuser'),
        ),
      ],
    );
  }
}