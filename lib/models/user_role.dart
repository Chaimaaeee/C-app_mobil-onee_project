// Les rôles possibles d'un compte (ceux de ton cahier des charges).
enum UserRole { agent, chefService, chefDivision, directeur, smc, admin }

// Les textes de chaque rôle.
extension UserRoleLabels on UserRole {
  // Texte complet : "Chef de service".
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

  // Texte court pour les badges : "Chef serv.".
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

  // Les chefs et l'administrateur ont DEUX comptes :
  //  - un compte responsable (ou administrateur) pour gérer,
  //  - un compte personnel pour soumettre leurs propres demandes.
  // Les autres rôles n'ont que le compte personnel.
  bool get hasTwoAccounts {
    return this == UserRole.chefService ||
        this == UserRole.chefDivision ||
        this == UserRole.admin;
  }

  // Titre du premier compte : "Compte responsable" ou "Compte administrateur".
  String get managerAccountTitle {
    return this == UserRole.admin ? 'Compte administrateur' : 'Compte responsable';
  }

  // Petite phrase qui explique à quoi sert ce compte.
  String get managerAccountHint {
    return this == UserRole.admin
        ? 'Accès à l\u2019espace administrateur'
        : 'Accès à l\u2019espace responsable';
  }
}