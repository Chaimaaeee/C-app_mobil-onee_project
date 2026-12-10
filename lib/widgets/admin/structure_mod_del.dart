import 'package:flutter/material.dart';

import '../../services/structure_service.dart';
import '../agent/field_decoration.dart';

// Les deux fenêtres qui montent du bas de l'écran :
//  - showDivisionSheet : ajouter ou modifier une division
//  - showServiceSheet  : ajouter ou modifier un service
// Chacune renvoie ce que l'administrateur a saisi (ou null s'il annule).

// Division : renvoie le nom saisi.
// [initialName] : le nom actuel quand on modifie (null = nouvelle division).
Future<String?> showDivisionSheet(BuildContext context, {String? initialName}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true, // pour que le clavier ne cache pas le champ
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (_) => _DivisionSheet(initialName: initialName),
  );
}

// Service : renvoie le nom saisi ET la division choisie.
Future<({String nom, String division})?> showServiceSheet(
  BuildContext context, {
  String? initialName,
  required String initialDivision,
}) {
  return showModalBottomSheet<({String nom, String division})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (_) => _ServiceSheet(
      initialName: initialName,
      initialDivision: initialDivision,
    ),
  );
}

// ---------------------------------------------------------------------------
// Fenêtre "division"
// ---------------------------------------------------------------------------
class _DivisionSheet extends StatefulWidget {
  final String? initialName;

  const _DivisionSheet({this.initialName});

  @override
  State<_DivisionSheet> createState() => _DivisionSheetState();
}

class _DivisionSheetState extends State<_DivisionSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;

  bool get _isEdit => widget.initialName != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _nom.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: _isEdit ? 'Modifier la division' : 'Nouvelle division',
      formKey: _formKey,
      onSave: _save,
      fields: [
        TextFormField(
          controller: _nom,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: fieldDecoration(
            label: 'Nom de la division *',
            hint: 'Ex : Division Développement',
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Saisissez le nom';
            if (StructureService.divisionExists(v,
                except: widget.initialName)) {
              return 'Cette division existe déjà';
            }
            return null;
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Fenêtre "service"
// ---------------------------------------------------------------------------
class _ServiceSheet extends StatefulWidget {
  final String? initialName;
  final String initialDivision;

  const _ServiceSheet({this.initialName, required this.initialDivision});

  @override
  State<_ServiceSheet> createState() => _ServiceSheetState();
}

class _ServiceSheetState extends State<_ServiceSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late String _division;

  bool get _isEdit => widget.initialName != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.initialName ?? '');
    _division = widget.initialDivision;
  }

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (nom: _nom.text.trim(), division: _division));
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: _isEdit ? 'Modifier le service' : 'Nouveau service',
      formKey: _formKey,
      onSave: _save,
      fields: [
        TextFormField(
          controller: _nom,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: fieldDecoration(
            label: 'Nom du service *',
            hint: 'Ex : Service Consultation',
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Saisissez le nom';
            if (StructureService.serviceExists(v,
                except: widget.initialName)) {
              return 'Ce service existe déjà';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: _division,
          isExpanded: true,
          decoration: fieldDecoration(label: 'Division *'),
          items: [
            for (final nom in StructureService.divisionNames)
              DropdownMenuItem(value: nom, child: Text(nom)),
          ],
          onChanged: (v) {
            if (v != null) _division = v;
          },
          validator: (v) => v == null ? 'Choisissez une division' : null,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Le cadre commun aux deux fenêtres : titre, champs, boutons.
// ---------------------------------------------------------------------------
class _SheetFrame extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final VoidCallback onSave;

  const _SheetFrame({
    required this.title,
    required this.formKey,
    required this.fields,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        // viewInsets.bottom : la hauteur du clavier.
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              ...fields,
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46)),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(46)),
                      onPressed: onSave,
                      child: const Text('Enregistrer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}