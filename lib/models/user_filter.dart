import 'app_user.dart';
import 'user_role.dart';

// Les filtres de la liste des utilisateurs.
enum UserFilter { tous, agents, chefs, admins }

extension UserFilterX on UserFilter {
  // Le texte de la pastille.
  String get label {
    return switch (this) {
      UserFilter.tous => 'Tous',
      UserFilter.agents => 'Agents',
      UserFilter.chefs => 'Chefs',
      UserFilter.admins => 'Admin',
    };
  }

  // Vrai si l'utilisateur correspond à ce filtre.
  bool matches(AppUser user) {
    return switch (this) {
      UserFilter.tous => true,
      UserFilter.agents => user.role == UserRole.agent,
      UserFilter.chefs => user.isChef,
      UserFilter.admins => user.role == UserRole.admin,
    };
  }
}