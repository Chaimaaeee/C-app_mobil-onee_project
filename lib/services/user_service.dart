
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/app_user.dart';
import '../models/user_filter.dart';
import '../models/user_role.dart';
import 'auth_service.dart';

class UserService {
  static const String nonApplicable = '—';

  static final ValueNotifier<List<AppUser>> users =
      ValueNotifier<List<AppUser>>([]);

  static List<AppUser> _responsablesCache = [];

  // --------------------------------------------------
  // CONFIGURATION API
  // --------------------------------------------------

  static Map<String, String> get _headers {
    final token = AuthService.token;

    if (token == null || token.isEmpty) {
      throw Exception(
        'Session expirée. Veuillez vous reconnecter.',
      );
    }

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _decode(
    http.Response response,
  ) {
    Map<String, dynamic> data;

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception();
      }

      data = decoded;
    } catch (_) {
      throw Exception('Réponse invalide du serveur.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      final errors = data['errors'];

      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          throw Exception(firstError.first.toString());
        }
      }

      throw Exception(
        data['message'] ?? 'Une erreur est survenue.',
      );
    }

    return data;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  static String _string(dynamic value) {
    return value?.toString() ?? '';
  }

  static const Map<String, String> _rolesLaravel = {
    'AGENT': 'AGENT',
    'CHEF_SERVICE': 'CHEF_SERVICE',
    'CHEF_DIVISION': 'CHEF_DIVISION',
    'DIRECTEUR': 'DIRECTEUR',
    'SMC': 'SMC',
    'ADMIN': 'ADMIN',
  };

  static String roleToLaravel(UserRole role) {
    return switch (role) {
      UserRole.agent => 'AGENT',
      UserRole.chefService => 'CHEF_SERVICE',
      UserRole.chefDivision => 'CHEF_DIVISION',
      UserRole.directeur => 'DIRECTEUR',
      UserRole.smc => 'SMC',
      UserRole.admin => 'ADMIN',
    };
  }

  static UserRole roleFromLaravel(String role) {
    return switch (role.toUpperCase()) {
      'AGENT' => UserRole.agent,
      'CHEF_SERVICE' => UserRole.chefService,
      'CHEF_DIVISION' => UserRole.chefDivision,
      'DIRECTEUR' => UserRole.directeur,
      'SMC' => UserRole.smc,
      'ADMIN' => UserRole.admin,
      _ => throw FormatException('Rôle inconnu : $role'),
    };
  }

  // --------------------------------------------------
  // CONVERSION JSON
  // --------------------------------------------------

  static AppUser _agentFromJson(
    Map<String, dynamic> agent,
    List<dynamic> comptes,
  ) {
    final roleValue = comptes.isNotEmpty
        ? _string(comptes.first['role'])
        : '';

    final role = roleFromLaravel(roleValue);

    String emailPersonnel = '';
    String? emailGestion;

    for (final compte in comptes) {
      final type = _string(compte['type_compte']);

      if (type == 'personnel') {
        emailPersonnel = _string(compte['email']);
      } else if (type == 'gestion') {
        emailGestion = _string(compte['email']);
      }
    }

    final division = agent['division'] is Map
        ? Map<String, dynamic>.from(agent['division'])
        : <String, dynamic>{};

    final service = agent['service'] is Map
        ? Map<String, dynamic>.from(agent['service'])
        : <String, dynamic>{};

    final solde = agent['solde'] is Map
        ? Map<String, dynamic>.from(agent['solde'])
        : <String, dynamic>{};

    final responsable = agent['responsable'] is Map
        ? Map<String, dynamic>.from(agent['responsable'])
        : <String, dynamic>{};

    final soldeValue =
        solde['solde_annuel'] ?? solde['solde_disponible'] ?? 0;

    final responsableNom = responsable.isEmpty
        ? nonApplicable
        : '${_string(responsable['prenom'])} '
                '${_string(responsable['nom'])}'
            .trim();

    return AppUser(
      agentId: _toInt(agent['id']),
      divisionId: _toInt(agent['division_id']),
      serviceId: _toInt(agent['service_id']),
      responsableId: _toInt(agent['responsable_id']),
      matricule: _string(agent['matricule']),
      nom: _string(agent['nom']),
      prenom: _string(agent['prenom']),
      role: role,
      division: _string(division['nom_division']).isEmpty
          ? nonApplicable
          : _string(division['nom_division']),
      service: _string(service['nom_service']).isEmpty
          ? nonApplicable
          : _string(service['nom_service']),
      responsable: responsableNom,
      situation: _string(agent['situation']),
      soldeConge: double.tryParse(soldeValue.toString())
              ?.round() ??
          0,
      telephone: _string(agent['telephone']),
      email: emailPersonnel,
      emailResponsable: emailGestion,
    );
  }

  // --------------------------------------------------
  // CHARGEMENT DES UTILISATEURS
  // --------------------------------------------------

  static Future<void> loadUsers() async {
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/users'),
      headers: _headers,
    );

    final data = _decode(response);

    final List<dynamic> result = data['users'] ?? [];

    // Regrouper les comptes par agent.
    // Un agent ayant deux comptes ne sera affiché qu'une fois.
    final Map<int, Map<String, dynamic>> agents = {};

    for (final item in result) {
      final compte = Map<String, dynamic>.from(item as Map);

      if (compte['agent'] is! Map) continue;

      final agent =
          Map<String, dynamic>.from(compte['agent']);

      final agentId = _toInt(agent['id']);

      if (agentId == null) continue;

      if (!agents.containsKey(agentId)) {
        agents[agentId] = {
          'agent': agent,
          'comptes': <dynamic>[],
        };
      }

      agents[agentId]!['comptes'].add(compte);
    }

    final List<AppUser> resultat = [];

    for (final element in agents.values) {
      resultat.add(
        _agentFromJson(
          element['agent'] as Map<String, dynamic>,
          element['comptes'] as List<dynamic>,
        ),
      );
    }

    users.value = resultat;
  }

  // --------------------------------------------------
  // RECHERCHE ET FILTRES
  // --------------------------------------------------

  static List<AppUser> filtered({
    String query = '',
    UserFilter filter = UserFilter.tous,
  }) {
    final q = query.trim().toLowerCase();

    return users.value.where((u) {
      final nomComplet = '${u.prenom} ${u.nom}'.toLowerCase();

      final matchesQuery = q.isEmpty ||
          nomComplet.contains(q) ||
          u.matricule.toLowerCase().contains(q);

      return matchesQuery && filter.matches(u);
    }).toList();
  }

  // --------------------------------------------------
  // VÉRIFICATIONS DES DOUBLONS
  // --------------------------------------------------

  static bool matriculeExists(String matricule) {
    return users.value.any(
      (u) => u.matricule.trim() == matricule.trim(),
    );
  }

  static bool emailExists(String email) {
    final e = email.trim().toLowerCase();

    if (e.isEmpty) return false;

    return users.value.any((u) {
      return u.email.trim().toLowerCase() == e ||
          u.emailResponsable?.trim().toLowerCase() == e;
    });
  }

  // --------------------------------------------------
  // VALIDATIONS
  // --------------------------------------------------

  static String? validateRequired(
    String? value,
    String message,
  ) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }

    return null;
  }

  static String? validateMatricule(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Saisissez le matricule';
    }

    if (matriculeExists(value)) {
      return 'Ce matricule existe déjà';
    }

    return null;
  }

  static String? validateSolde(String? value) {
    final n = double.tryParse((value ?? '').trim());

    if (n == null || n < 0 || n > 999.99) {
      return 'Solde invalide';
    }

    return null;
  }

  static String? validateEmail(
    String? value, {
    String? other,
  }) {
    final email = (value ?? '').trim().toLowerCase();

    if (email.isEmpty) {
      return 'Saisissez un e-mail';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email)) {
      return 'E-mail mal formaté';
    }

    if (emailExists(email)) {
      return 'Cet e-mail existe déjà';
    }

    if (other != null &&
        email == other.trim().toLowerCase()) {
      return 'Les deux comptes doivent avoir des e-mails différents';
    }

    return null;
  }

  // --------------------------------------------------
  // RESPONSABLES DEPUIS LARAVEL
  // --------------------------------------------------

  static Future<List<AppUser>> fetchResponsables({
    required UserRole role,
    int? divisionId,
    int? serviceId,
  }) async {
    if (role == UserRole.directeur) {
      return [];
    }

    final query = <String, String>{
      'role': roleToLaravel(role),
    };

    if (divisionId != null) {
      query['division_id'] = divisionId.toString();
    }

    if (serviceId != null) {
      query['service_id'] = serviceId.toString();
    }

    final uri = Uri.parse(
      '${AuthService.baseUrl}/users/responsables',
    ).replace(queryParameters: query);

    final response = await http.get(
      uri,
      headers: _headers,
    );

    final data = _decode(response);

    final List<dynamic> result =
        data['responsables'] ?? [];

    final responsables = result.map((item) {
      final agent =
          Map<String, dynamic>.from(item as Map);

      final comptes = agent['users'] is List
          ? List<dynamic>.from(agent['users'])
          : <dynamic>[];

      return _agentFromJson(agent, comptes);
    }).toList();

    _responsablesCache = responsables;

    return responsables;
  }

  // Cache utilisé par les anciens écrans.
  static List<AppUser> responsablesPour({
    required UserRole role,
    String? division,
    String? service,
  }) {
    return _responsablesCache.where((u) {
      switch (role) {
        case UserRole.agent:
        case UserRole.admin:
        case UserRole.smc:
          return u.role == UserRole.chefService &&
              u.division == division &&
              u.service == service;

        case UserRole.chefService:
          return u.role == UserRole.chefDivision &&
              u.division == division;

        case UserRole.chefDivision:
          return u.role == UserRole.directeur;

        case UserRole.directeur:
          return false;
      }
    }).toList();
  }

  static String? validateResponsable({
    required String? responsable,
    required UserRole role,
    String? division,
    String? service,
  }) {
    if (responsable == null || responsable.trim().isEmpty) {
      return 'Choisissez un responsable';
    }

    final disponibles = responsablesPour(
      role: role,
      division: division,
      service: service,
    );

    if (disponibles.isEmpty) {
      return 'Aucun responsable disponible pour cette affectation';
    }

    final existe = disponibles.any(
      (u) => u.nomComplet == responsable ||
          u.nom == responsable,
    );

    if (!existe) {
      return 'Le responsable sélectionné n’est pas valide';
    }

    return null;
  }

  // --------------------------------------------------
  // CRÉATION D'UN OBJET APPUSER
  // --------------------------------------------------

  static AppUser createUser({
    required String matricule,
    required String nom,
    String prenom = '',
    required UserRole role,
    required String? division,
    required String? service,
    required String? responsable,
    required String situation,
    required int soldeConge,
    required String telephone,
    required String emailPersonnel,
    required String emailResponsable,
    int? divisionId,
    int? serviceId,
    int? responsableId,
  }) {
    final isDirector = role == UserRole.directeur;

    final hasManagerAccount =
        role.hasTwoAccounts || isDirector;

    return AppUser(
      agentId: null,
      divisionId: isDirector ? null : divisionId,
      serviceId: isDirector || role == UserRole.chefDivision
          ? null
          : serviceId,
      responsableId: isDirector ? null : responsableId,
      matricule: matricule.trim(),
      nom: nom.trim(),
      prenom: prenom.trim(),
      role: role,
      division: isDirector
          ? nonApplicable
          : division ?? nonApplicable,
      service: isDirector || role == UserRole.chefDivision
          ? nonApplicable
          : service ?? nonApplicable,
      responsable: isDirector
          ? nonApplicable
          : responsable ?? nonApplicable,
      situation: situation,
      soldeConge: soldeConge,
      telephone: telephone.trim(),
      email: isDirector ? '' : emailPersonnel.trim(),
      emailResponsable:
          hasManagerAccount ? emailResponsable.trim() : null,
    );
  }

  // --------------------------------------------------
  // CONSTRUCTION DU CORPS DE REQUÊTE
  // --------------------------------------------------

  static Map<String, dynamic> _buildPayload(
    AppUser user, {
    required String? passwordPersonnel,
    required String? passwordResponsable,
    bool isUpdate = false,
  }) {
    if (user.prenom.trim().isEmpty) {
      throw Exception(
        'Le prénom est obligatoire. '
        'Il faut renseigner séparément le nom et le prénom.',
      );
    }

    final comptes = <Map<String, dynamic>>[];

    if (user.role != UserRole.directeur) {
      comptes.add({
        'type_compte': 'personnel',
        'email': user.email,
        'password': passwordPersonnel ?? '',
      });
    }

    if (user.role.hasTwoAccounts ||
        user.role == UserRole.directeur) {
      comptes.add({
        'type_compte': 'gestion',
        'email': user.emailResponsable ?? '',
        'password': passwordResponsable ?? '',
      });
    }

    return {
      'matricule': user.matricule,
      'nom': user.nom,
      'prenom': user.prenom,
      'role': roleToLaravel(user.role),
      'division_id': user.divisionId,
      'service_id': user.serviceId,
      'responsable_id': user.responsableId,
      'telephone': user.telephone.isEmpty
          ? null
          : user.telephone,
      'situation': user.situation,
      'solde_annuel': user.role == UserRole.directeur
          ? null
          : user.soldeConge,
      'comptes': comptes,
    };
  }

  // --------------------------------------------------
  // AJOUT VIA LARAVEL
  // --------------------------------------------------

  static Future<void> add(
    AppUser user, {
    required String passwordPersonnel,
    String? passwordResponsable,
  }) async {
    final payload = _buildPayload(
      user,
      passwordPersonnel: passwordPersonnel,
      passwordResponsable: passwordResponsable,
    );

    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/users'),
      headers: _headers,
      body: jsonEncode(payload),
    );

    _decode(response);

    await loadUsers();
  }

  // --------------------------------------------------
  // MODIFICATION VIA LARAVEL
  // --------------------------------------------------

  static Future<void> update(
    AppUser user, {
    String? passwordPersonnel,
    String? passwordResponsable,
  }) async {
    if (user.agentId == null) {
      throw Exception('Identifiant de l’agent introuvable.');
    }

    final payload = _buildPayload(
      user,
      passwordPersonnel: passwordPersonnel,
      passwordResponsable: passwordResponsable,
      isUpdate: true,
    );

    // En modification, les mots de passe vides ne doivent
    // pas être envoyés comme des mots de passe obligatoires.
    for (final compte in payload['comptes'] as List) {
      if ((compte['password'] as String).isEmpty) {
        compte['password'] = null;
      }
    }

    final response = await http.put(
      Uri.parse(
        '${AuthService.baseUrl}/users/${user.agentId}',
      ),
      headers: _headers,
      body: jsonEncode(payload),
    );

    _decode(response);

    await loadUsers();
  }

  // --------------------------------------------------
  // SUPPRESSION VIA LARAVEL
  // --------------------------------------------------

  static Future<void> deleteUser(int agentId) async {
    final response = await http.delete(
      Uri.parse('${AuthService.baseUrl}/users/$agentId'),
      headers: _headers,
    );

    _decode(response);

    users.value = users.value
        .where((u) => u.agentId != agentId)
        .toList();
  }

  // --------------------------------------------------
  // COMPTAGE POUR STRUCTURES
  // --------------------------------------------------

  static int countInDivision(String division) {
    return users.value
        .where((u) => u.division == division)
        .length;
  }

  static int countInService(String service) {
    return users.value
        .where((u) => u.service == service)
        .length;
  }

  // --------------------------------------------------
  // RENOMMAGE LOCAL POUR STRUCTURES
  // --------------------------------------------------

  static void renameDivision(
    String ancien,
    String nouveau,
  ) {
    users.value = [
      for (final u in users.value)
        u.division == ancien
            ? u.copyWith(division: nouveau)
            : u,
    ];
  }

  static void renameService(
    String ancien,
    String nouveau,
    String division,
  ) {
    users.value = [
      for (final u in users.value)
        u.service == ancien
            ? u.copyWith(
                service: nouveau,
                division: division,
              )
            : u,
    ];
  }
}
