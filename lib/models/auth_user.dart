
import 'user_role.dart';

enum AccountType {
  personnel,
  gestion,
}

class AuthUser {
  final int id;
  final int? agentId;
  final String email;
  final UserRole role;
  final AccountType accountType;
  final String? token;
  final Map<String, dynamic>? agent;

  const AuthUser({
    required this.id,
    this.agentId,
    required this.email,
    required this.role,
    required this.accountType,
    this.token,
    this.agent,
  });

  bool get isPersonalAccount =>
      accountType == AccountType.personnel;

  bool get isGestionAccount =>
      accountType == AccountType.gestion;

  bool get isResponsibleAccount => isGestionAccount;

  bool get isAdmin =>
      role == UserRole.admin &&
      accountType == AccountType.gestion;

  factory AuthUser.fromJson(
    Map<String, dynamic> json, {
    String? token,
  }) {
    const roles = {
      'AGENT': UserRole.agent,
      'CHEF_SERVICE': UserRole.chefService,
      'CHEF_DIVISION': UserRole.chefDivision,
      'DIRECTEUR': UserRole.directeur,
      'SMC': UserRole.smc,
      'ADMIN': UserRole.admin,
    };

    const accountTypes = {
      'personnel': AccountType.personnel,
      'gestion': AccountType.gestion,
    };

    final roleValue =
        json['role']?.toString().toUpperCase();

    final accountValue =
        json['type_compte']?.toString().toLowerCase();

    final role = roles[roleValue];
    final accountType = accountTypes[accountValue];

    if (role == null) {
      throw FormatException('Rôle inconnu : $roleValue');
    }

    if (accountType == null) {
      throw FormatException(
        'Type de compte inconnu : $accountValue',
      );
    }

    return AuthUser(
      id: int.parse(json['id'].toString()),
      agentId: json['agent_id'] == null
          ? null
          : int.parse(json['agent_id'].toString()),
      email: json['email'].toString(),
      role: role,
      accountType: accountType,
      token: token,
      agent: json['agent'] is Map
          ? Map<String, dynamic>.from(json['agent'])
          : null,
    );
  }
}
