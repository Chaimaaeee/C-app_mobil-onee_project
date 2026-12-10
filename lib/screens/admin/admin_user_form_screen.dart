import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../../services/structure_service.dart';
import '../../services/user_service.dart';
import '../../widgets/admin/account_form_section.dart';
import '../../widgets/agent/field_decoration.dart';

const _gap = SizedBox(height: 14);

// Formulaire : ajouter un utilisateur.
// - La liste des services dépend de la division choisie.
// - Les chefs et l'administrateur ont deux comptes
//   (responsable / administrateur + personnel), les autres un seul.
class AdminUserFormScreen extends StatefulWidget {
  const AdminUserFormScreen({super.key});

  @override
  State<AdminUserFormScreen> createState() => _AdminUserFormScreenState();
}

class _AdminUserFormScreenState extends State<AdminUserFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Les champs texte.
  final _matricule = TextEditingController();
  final _nom = TextEditingController();
  final _solde = TextEditingController();
  final _telephone = TextEditingController();
  final _emailPerso = TextEditingController();
  final _pwdPerso = TextEditingController();
  final _emailResp = TextEditingController();
  final _pwdResp = TextEditingController();

  // Les listes déroulantes (null = rien choisi).
  UserRole? _role;
  String? _responsable;
  String? _situation;
  String? _division;
  String? _service;

  bool _saving = false;

  // Vrai si le rôle choisi a deux comptes.
  bool get _twoAccounts => _role?.hasTwoAccounts ?? false;

  @override
  void dispose() {
    for (final c in [
      _matricule, _nom, _solde, _telephone,
      _emailPerso, _pwdPerso, _emailResp, _pwdResp,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // --- Règles de validation ---

  String? _required(String? v, String message) {
    return (v == null || v.trim().isEmpty) ? message : null;
  }

  String? _matriculeError(String? v) {
    if (v == null || v.trim().isEmpty) return 'Saisissez le matricule';
    if (UserService.matriculeExists(v)) return 'Ce matricule existe déjà';
    return null;
  }

  String? _soldeError(String? v) {
    final n = int.tryParse((v ?? '').trim());
    return (n == null || n < 0) ? 'Solde invalide' : null;
  }

  // [other] : l'e-mail de l'autre compte (ils doivent être différents).
  String? _emailError(String? v, {String? other}) {
    final e = (v ?? '').trim().toLowerCase();
    if (e.isEmpty) return 'Saisissez un e-mail';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return 'E-mail mal formaté';
    }
    if (UserService.emailExists(e)) return 'Cet e-mail existe déjà';
    if (other != null && e == other.trim().toLowerCase()) {
      return 'Les deux comptes doivent avoir des e-mails différents';
    }
    return null;
  }

  // --- Enregistrement ---

  Future<void> _save() async {
    // 1. Vérifier tous les champs.
    if (!_formKey.currentState!.validate()) return;

    final navigator = Navigator.of(context);

    // 2. Construire l'utilisateur avec ce qui est rempli.
    final user = AppUser(
      matricule: _matricule.text.trim(),
      nom: _nom.text.trim(),
      role: _role!,
      service: _service!,
      division: _division!,
      responsable: _responsable!,
      situation: _situation!,
      soldeConge: int.parse(_solde.text.trim()),
      telephone: _telephone.text.trim(),
      email: _emailPerso.text.trim(),
      emailResponsable: _twoAccounts ? _emailResp.text.trim() : null,
    );

    // 3. Envoyer, puis revenir à la liste (true = un utilisateur a été ajouté).
    setState(() => _saving = true);
    await UserService.add(
      user,
      passwordPersonnel: _pwdPerso.text,
      passwordResponsable: _twoAccounts ? _pwdResp.text : null,
    );
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final services =
        _division == null ? <String>[] : StructureService.servicesOf(_division!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un utilisateur'),
        scrolledUnderElevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            // ---------- Identité ----------
            const _SectionTitle('Identité'),
            TextFormField(
              controller: _matricule,
              decoration:
                  fieldDecoration(label: 'Matricule *', hint: 'Ex : 12345'),
              validator: _matriculeError,
            ),
            _gap,
            TextFormField(
              controller: _nom,
              decoration: fieldDecoration(
                  label: 'Nom complet *', hint: 'Ex : Ahmed Benali'),
              validator: (v) => _required(v, 'Saisissez le nom complet'),
            ),

            // ---------- Poste ----------
            const _SectionTitle('Poste'),
            DropdownButtonFormField<UserRole>(
              isExpanded: true,
              decoration: fieldDecoration(label: 'Rôle *'),
              hint: const Text('-- Sélectionnez --'),
              items: [
                for (final r in UserRole.values)
                  DropdownMenuItem(value: r, child: Text(r.label)),
              ],
              // Changer le rôle affiche ou cache le compte responsable.
              onChanged: (v) => setState(() => _role = v),
              validator: (v) => v == null ? 'Choisissez un rôle' : null,
            ),
            _gap,
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: fieldDecoration(label: 'Responsable *'),
              hint: const Text('-- Sélectionnez --'),
              items: [
                for (final nom in UserService.responsables())
                  DropdownMenuItem(value: nom, child: Text(nom)),
              ],
              onChanged: (v) => _responsable = v,
              validator: (v) => v == null ? 'Choisissez un responsable' : null,
            ),
            _gap,
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: fieldDecoration(label: 'Situation administrative *'),
              hint: const Text('-- Sélectionnez --'),
              items: const [
                DropdownMenuItem(value: 'Titulaire', child: Text('Titulaire')),
                DropdownMenuItem(
                    value: 'Contractuel', child: Text('Contractuel')),
              ],
              onChanged: (v) => _situation = v,
              validator: (v) => v == null ? 'Choisissez la situation' : null,
            ),
            _gap,
            TextFormField(
              controller: _solde,
              keyboardType: TextInputType.number,
              decoration:
                  fieldDecoration(label: 'Solde congé (jours) *', hint: 'Ex : 22'),
              validator: _soldeError,
            ),
            _gap,
            // Division : quand elle change, le service est remis à zéro.
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: fieldDecoration(label: 'Division *'),
              hint: const Text('-- Sélectionnez --'),
              items: [
                for (final nom in StructureService.divisionNames)
                  DropdownMenuItem(value: nom, child: Text(nom)),
              ],
              onChanged: (v) => setState(() {
                _division = v;
                _service = null;
              }),
              validator: (v) => v == null ? 'Choisissez une division' : null,
            ),
            _gap,
            // Service : seulement les services de la division choisie.
            // La "key" recrée la liste quand la division change.
            DropdownButtonFormField<String>(
              key: ValueKey(_division),
              isExpanded: true,
              decoration: fieldDecoration(label: 'Service *'),
              hint: const Text('-- Sélectionnez --'),
              disabledHint: const Text('Sélectionnez d\u2019abord une division'),
              items: [
                for (final s in services)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: _division == null ? null : (v) => _service = v,
              validator: (v) => v == null ? 'Choisissez un service' : null,
            ),
            if (_division != null && services.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  'Cette division n\u2019a pas encore de services.',
                  style: TextStyle(fontSize: 12, color: colors.error),
                ),
              ),

            // ---------- Contact ----------
            const _SectionTitle('Contact'),
            TextFormField(
              controller: _telephone,
              keyboardType: TextInputType.phone,
              decoration: fieldDecoration(
                  label: 'Téléphone *', hint: '06 00 00 00 00'),
              validator: (v) => _required(v, 'Saisissez le téléphone'),
            ),

            // ---------- Comptes ----------
            const _SectionTitle('Comptes de connexion'),
            // Compte responsable / administrateur : seulement pour les chefs
            // et l'administrateur.
            if (_twoAccounts && _role != null)
              AccountFormSection(
                title: _role!.managerAccountTitle,
                hint: _role!.managerAccountHint,
                emailController: _emailResp,
                passwordController: _pwdResp,
                emailValidator: (v) =>
                    _emailError(v, other: _emailPerso.text),
              ),
            // Compte personnel : pour tout le monde.
            AccountFormSection(
              title: 'Compte personnel',
              hint: 'Accès à l\u2019espace de soumission des demandes',
              emailController: _emailPerso,
              passwordController: _pwdPerso,
              emailValidator: (v) => _emailError(v),
            ),
          ],
        ),
      ),
      // Les boutons restent visibles en bas.
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46)),
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46)),
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Enregistrement...' : 'Enregistrer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Titre d'une section du formulaire (privé : utilisé seulement ici).
class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}