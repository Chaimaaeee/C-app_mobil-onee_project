
enum UserRole {
  agent,
  chefService,
  chefDivision,
  directeur,
  smc,
  admin
}

extension UserRoleLabels on UserRole {
  String get label {
    return switch (this) {
      UserRole.agent => 'Agent',
      UserRole.chefService => 'Chef de service',
      UserRole.chefDivision => 'Chef de division',
      UserRole.directeur => 'Directeur',
      UserRole.smc => 'Service Moyens Communs',
      UserRole.admin => 'Administrateur',
    };
  }

  String get shortLabel {
    return switch (this) {
      UserRole.agent => 'Agent',
      UserRole.chefService => 'Chef serv.',
      UserRole.chefDivision => 'Chef div.',
      UserRole.directeur => 'Directeur',
      UserRole.smc => 'SMC',
      UserRole.admin => 'Admin',
    };
  }

  bool get hasTwoAccounts {
    return this == UserRole.chefService ||
        this == UserRole.chefDivision ||
        this == UserRole.admin ||
        this == UserRole.smc;
  }

  bool get isManagerAccountOnly {
    return this == UserRole.directeur;
  }

  String get managerAccountTitle {
    return this == UserRole.admin
        ? 'Compte administrateur'
        : 'Compte responsable';
  }

  String get managerAccountHint {
    return this == UserRole.admin
        ? 'Accès à l’espace administrateur'
        : 'Accès à l’espace responsable';
  }
}
