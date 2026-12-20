import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../../services/user_service.dart';
import '../../services/structure_service.dart';

class AdminUserFormScreen extends StatefulWidget {
  final AppUser? user;
  const AdminUserFormScreen({super.key, this.user});

  @override
  State<AdminUserFormScreen> createState() => _AdminUserFormScreenState();
}

class _AdminUserFormScreenState extends State<AdminUserFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _matriculeController = TextEditingController();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _soldeController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _adresseController = TextEditingController();
  final _directionController = TextEditingController();
  bool _hidePersonalPassword = true;
  bool _hideGestionPassword = true;

  final _emailPersonnelController = TextEditingController();
  final _passwordPersonnelController = TextEditingController();

  final _emailGestionController = TextEditingController();
  final _passwordGestionController = TextEditingController();

  UserRole? _role;
  String? _division;
  String? _service;
  String? _situation;
  int? _responsableId;

  List<AppUser> _responsables = [];

  bool _loadingStructure = true;
  bool _loadingResponsables = false;
  int _responsablesRequest = 0;
  bool _saving = false;

  String? _errorStructure;

  static const _situations = ['Titulaire', 'Stagiaire'];

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    if (user != null) {
      _matriculeController.text = user.matricule;
      _nomController.text = user.nom;
      _prenomController.text = user.prenom;
      _telephoneController.text = user.telephone;
      _adresseController.text = user.adresse;
      _directionController.text = user.direction;
      _soldeController.text = user.soldeConge.toString();
      _emailPersonnelController.text = user.email;
      _emailGestionController.text = user.emailResponsable ?? '';
      _role = user.role;
      _situation = _situations
          .where((v) => v.toLowerCase() == user.situation.trim().toLowerCase())
          .firstOrNull;
    }
    _loadStructure();
  }

  @override
  void dispose() {
    _matriculeController.dispose();
    _nomController.dispose();
    _prenomController.dispose();
    _soldeController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    _directionController.dispose();
    _emailPersonnelController.dispose();
    _passwordPersonnelController.dispose();
    _emailGestionController.dispose();
    _passwordGestionController.dispose();
    super.dispose();
  }

  // Règles d'affichage selon le rôle.
  bool get _isDirector => _role == UserRole.directeur;

  bool get _needsDivision => _role != null && !_isDirector;

  // Les champs restent visibles même avant le choix du rôle.
  bool get _canSelectDivision => !_isDirector;
  bool get _canSelectService =>
      !_isDirector && _role != UserRole.chefDivision;

  bool get _needsService =>
      _role == UserRole.agent ||
      _role == UserRole.chefService ||
      _role == UserRole.smc ||
      _role == UserRole.admin;

  bool get _hasPersonalAccount => !_isDirector;

  bool get _hasGestionAccount =>
      _role == UserRole.chefService ||
      _role == UserRole.chefDivision ||
      _role == UserRole.directeur ||
      _role == UserRole.smc ||
      _role == UserRole.admin;

  // Retrouver l'identifiant de la division sélectionnée.
  int? get _divisionId {
    if (_division == null) return null;

    for (final division in StructureService.divisions.value) {
      if (division.nom == _division) {
        return division.id;
      }
    }

    return null;
  }

  // Retrouver l'identifiant du service sélectionné.
  int? get _serviceId {
    if (_service == null) return null;

    for (final division in StructureService.divisions.value) {
      for (final service in division.services) {
        if (service.nom == _service && division.nom == _division) {
          return service.id;
        }
      }
    }

    return null;
  }

  // Services disponibles dans la division sélectionnée.
  List<String> get _serviceNames {
    if (_division == null) return [];

    for (final division in StructureService.divisions.value) {
      if (division.nom == _division) {
        return division.services.map((s) => s.nom).toList();
      }
    }

    return [];
  }

  List<String> get _divisionNames =>
      StructureService.divisions.value.map((division) => division.nom).toList();

  Future<void> _loadStructure() async {
    try {
      await StructureService.loadDivisions();

      if (!mounted) return;

      final user = widget.user;
      if (user != null) {
        final division = StructureService.divisions.value
            .where((d) => d.id == user.divisionId)
            .firstOrNull;
        _division = _canSelectDivision ? division?.nom : null;
        _service = _canSelectService
            ? division?.services
                .where((s) => s.id == user.serviceId)
                .firstOrNull
                ?.nom
            : null;
        await _loadResponsables(initialId: user.responsableId);
        if (!mounted) return;
      }
      setState(() {
        _loadingStructure = false;
        _errorStructure = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingStructure = false;
        _errorStructure = e.toString();
      });
    }
  }

  // Charger les responsables selon le rôle et la structure.
  Future<void> _loadResponsables({int? initialId}) async {
    final request = ++_responsablesRequest;
    final role = _role;
    final divisionId = _divisionId;
    final serviceId = _serviceId;

    if (role == null ||
        _isDirector ||
        (_needsDivision && divisionId == null) ||
        (_needsService && serviceId == null)) {
      setState(() {
        _responsables = [];
        _responsableId = null;
        _loadingResponsables = false;
      });
      return;
    }

    setState(() {
      _loadingResponsables = true;
      _responsables = [];
      _responsableId = null;
    });

    try {
      final result = await UserService.fetchResponsables(
        role: role,
        divisionId: divisionId,
        serviceId: serviceId,
      );

      // Ignorer une réponse si l'affectation a changé entre-temps.
      if (!mounted || request != _responsablesRequest) return;

      setState(() {
        _responsables = result
            .where((r) => r.agentId != null && r.agentId != widget.user?.agentId)
            .toList();
        if (_responsables.any((r) => r.agentId == initialId)) {
          _responsableId = initialId;
        }
        _loadingResponsables = false;
      });
    } catch (e) {
      if (!mounted || request != _responsablesRequest) return;

      setState(() {
        _loadingResponsables = false;
      });

      _showMessage(
        'Impossible de charger les responsables : $e',
        isError: true,
      );
    }
  }

  void _onRoleChanged(UserRole? role) {
    setState(() {
      _role = role;
      if (!_canSelectDivision) _division = null;
      if (!_canSelectService) _service = null;
      _responsableId = null;
      _responsables = [];
    });

    _loadResponsables();
  }

  void _onDivisionChanged(String? value) {
    setState(() {
      _division = value;
      _service = null;
      _responsableId = null;
      _responsables = [];
    });

    _loadResponsables();
  }

  void _onServiceChanged(String? value) {
    setState(() {
      _service = value;
      _responsableId = null;
      _responsables = [];
    });

    _loadResponsables();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ce champ est obligatoire.';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir une adresse e-mail.';
    }

    final email = value.trim();

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Adresse e-mail invalide.';
    }

    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez saisir un mot de passe.';
    }

    if (value.length < 8) {
      return 'Minimum 8 caractères.';
    }

    return null;
  }

  String? _soldeValidator(String? value) {
    if (_isDirector) return null;

    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir le solde annuel.';
    }

    final solde = int.tryParse(value);

    if (solde == null || solde < 0) {
      return 'Saisissez un nombre entier positif.';
    }

    return null;
  }

  Future<void> _save() async {
    if (_saving) return;

    if (_role == null) {
      _showMessage('Veuillez choisir un rôle.', isError: true);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_needsDivision && _divisionId == null) {
      _showMessage('Veuillez choisir une division.', isError: true);
      return;
    }

    if (_needsService && _serviceId == null) {
      _showMessage('Veuillez choisir un service.', isError: true);
      return;
    }

    if (!_isDirector && _responsableId == null) {
      _showMessage(
        'Veuillez choisir un responsable hiérarchique.',
        isError: true,
      );
      return;
    }

    final selectedResponsible = _responsables
        .where((item) => item.agentId == _responsableId)
        .firstOrNull;

    if (!_isDirector && selectedResponsible == null) {
      _showMessage(
        'Le responsable sélectionné est introuvable.',
        isError: true,
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final user = UserService.createUser(
        agentId: widget.user?.agentId,
        matricule: _matriculeController.text.trim(),
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        role: _role!,
        division: _division,
        service: _service,
        responsable: selectedResponsible?.nomComplet ?? '—',
        situation: _situation!,
        soldeConge: _isDirector ? 0 : int.parse(_soldeController.text.trim()),
        telephone: _telephoneController.text.trim(),
        adresse: _adresseController.text.trim(),
        direction: _directionController.text.trim(),
        emailPersonnel: _hasPersonalAccount
            ? _emailPersonnelController.text.trim()
            : '',
        emailResponsable: _hasGestionAccount
            ? _emailGestionController.text.trim()
            : '',
        divisionId: _divisionId,
        serviceId: _serviceId,
        responsableId: _responsableId,
      );

      if (widget.user != null) {
        await UserService.update(
          user,
          passwordPersonnel: _passwordPersonnelController.text,
          passwordResponsable: _passwordGestionController.text,
        );
      } else {
        await UserService.add(
          user,
          passwordPersonnel: _hasPersonalAccount
              ? _passwordPersonnelController.text
              : '',
          passwordResponsable: _hasGestionAccount
              ? _passwordGestionController.text
              : null,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage('Erreur lors de l’enregistrement : $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      readOnly: readOnly,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: suffixIcon,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSection({
    required String title,
    required IconData icon,
    required TextEditingController emailController,
    required TextEditingController passwordController,
  }) {
    final isPersonal = passwordController == _passwordPersonnelController;
    final hidden = isPersonal ? _hidePersonalPassword : _hideGestionPassword;
    final existing = passwordController == _passwordPersonnelController
        ? widget.user?.email.isNotEmpty == true
        : widget.user?.emailResponsable?.isNotEmpty == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title, icon),
        _buildTextField(
          label: 'Adresse e-mail',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          validator: _emailValidator,
        ),
        const SizedBox(height: 12),
        _buildTextField(
          label: existing
              ? 'Nouveau mot de passe (facultatif)'
              : 'Mot de passe',
          controller: passwordController,
          obscureText: hidden,
          suffixIcon: IconButton(
            tooltip: hidden ? 'Afficher le mot de passe' : 'Masquer le mot de passe',
            icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() {
              if (isPersonal) {
                _hidePersonalPassword = !_hidePersonalPassword;
              } else {
                _hideGestionPassword = !_hideGestionPassword;
              }
            }),
          ),
          validator: (v) => existing && (v == null || v.isEmpty)
              ? null
              : _passwordValidator(v),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (_loadingStructure) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.user == null
                ? 'Ajouter un utilisateur'
                : 'Modifier l’utilisateur',
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorStructure != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.user == null
                ? 'Ajouter un utilisateur'
                : 'Modifier l’utilisateur',
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Impossible de charger les divisions et services.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _errorStructure!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.error),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _loadingStructure = true;
                      _errorStructure = null;
                    });
                    _loadStructure();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.user == null
              ? 'Ajouter un utilisateur'
              : 'Modifier l’utilisateur',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionTitle(
              'Informations personnelles',
              Icons.person_outline,
            ),

            _buildTextField(
              label: 'Matricule',
              controller: _matriculeController,
              validator: _requiredValidator,
            ),

            const SizedBox(height: 12),

            _buildTextField(
              label: 'Nom',
              controller: _nomController,
              validator: _requiredValidator,
            ),

            const SizedBox(height: 12),

            _buildTextField(
              label: 'Prénom',
              controller: _prenomController,
              validator: _requiredValidator,
            ),

            const SizedBox(height: 12),

            _buildTextField(
              label: 'Téléphone',
              controller: _telephoneController,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 12),
            _buildTextField(
              label: 'Adresse',
              controller: _adresseController,
              keyboardType: TextInputType.streetAddress,
              validator: (value) => (value?.length ?? 0) > 255 ? 'Maximum 255 caractères.' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _situation,
              decoration: const InputDecoration(
                labelText: 'Situation',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null ? "Choisissez une situation" : null,
              items: _situations.map((situation) {
                return DropdownMenuItem(
                  value: situation,
                  child: Text(situation),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _situation = value;
                });
              },
            ),

            const SizedBox(height: 20),

            _buildSectionTitle(
              'Affectation et rôle',
              Icons.account_tree_outlined,
            ),

            _buildTextField(
              label: 'Direction',
              controller: _directionController,
              validator: (value) => (value?.length ?? 0) > 255 ? 'Maximum 255 caractères.' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<UserRole>(
              initialValue: _role,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Rôle',
                border: OutlineInputBorder(),
              ),
              items: UserRole.values.map((role) {
                return DropdownMenuItem<UserRole>(
                  value: role,
                  child: Text(role.label, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              validator: (value) =>
                  value == null ? 'Veuillez choisir un rôle.' : null,
              onChanged: _onRoleChanged,
            ),

            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('division-$_role'),
              initialValue: _division,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Division',
                border: const OutlineInputBorder(),
                helperMaxLines: 2,
                helperText: !_canSelectDivision
                    ? 'Non applicable pour ce rôle.'
                    : _divisionNames.isEmpty
                        ? 'Aucune division disponible.'
                        : null,
              ),
              items: _divisionNames.map((name) {
                return DropdownMenuItem(
                  value: name,
                  child: Text(name, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              validator: (value) =>
                  _needsDivision && value == null
                      ? 'Choisissez une division.'
                      : null,
              onChanged: _canSelectDivision && _divisionNames.isNotEmpty
                  ? _onDivisionChanged
                  : null,
            ),

            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('service-$_role-$_division'),
              initialValue: _service,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Service',
                border: const OutlineInputBorder(),
                helperMaxLines: 2,
                helperText: !_canSelectService
                    ? 'Non applicable pour ce rôle.'
                    : _division == null
                        ? 'Choisissez d’abord une division.'
                        : _serviceNames.isEmpty
                            ? 'Aucun service disponible dans cette division.'
                            : null,
              ),
              items: _serviceNames.map((name) {
                return DropdownMenuItem(
                  value: name,
                  child: Text(name, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              validator: (value) =>
                  _needsService && value == null
                      ? 'Choisissez un service.'
                      : null,
              onChanged: _canSelectService &&
                      _division != null &&
                      _serviceNames.isNotEmpty
                  ? _onServiceChanged
                  : null,
            ),

            if (_role != null && !_isDirector) ...[
              const SizedBox(height: 12),
              _buildTextField(
                label: 'Solde annuel de congé',
                controller: _soldeController,
                readOnly:
                    widget.user != null &&
                    widget.user!.role != UserRole.directeur,
                keyboardType: TextInputType.number,
                validator: _soldeValidator,
              ),
            ],

            if (_role != null && !_isDirector) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                key: ValueKey(
                  'responsable-$_responsablesRequest-$_loadingResponsables',
                ),
                initialValue: _responsableId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Responsable hiérarchique',
                  border: const OutlineInputBorder(),
                  helperText: _loadingResponsables
                      ? 'Chargement des responsables...'
                      : null,
                ),
                items: _responsables.map((responsable) {
                  return DropdownMenuItem<int>(
                    value: responsable.agentId,
                    child: Text(
                      responsable.nomComplet,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: _loadingResponsables || _responsables.isEmpty
                    ? null
                    : (value) {
                        setState(() {
                          _responsableId = value;
                        });
                      },
                validator: (value) {
                  if (_isDirector) return null;
                  if (value == null) {
                    return 'Veuillez choisir un responsable.';
                  }
                  return null;
                },
              ),
              if (!_loadingResponsables && _responsables.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Aucun responsable disponible pour cette affectation.',
                    style: TextStyle(color: colors.error, fontSize: 12),
                  ),
                ),
            ],

            if (_hasPersonalAccount) ...[
              const SizedBox(height: 24),
              _buildAccountSection(
                title: 'Compte personnel',
                icon: Icons.person,
                emailController: _emailPersonnelController,
                passwordController: _passwordPersonnelController,
              ),
            ],

            if (_hasGestionAccount) ...[
              const SizedBox(height: 24),
              _buildAccountSection(
                title: _role == UserRole.directeur
                    ? 'Compte de gestion'
                    : 'Compte responsable / gestion',
                icon: Icons.admin_panel_settings_outlined,
                emailController: _emailGestionController,
                passwordController: _passwordGestionController,
              ),
            ],

            const SizedBox(height: 28),

            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_saving ? 'Enregistrement...' : 'Enregistrer'),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
