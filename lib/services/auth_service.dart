// Service : connexion, déconnexion et mot de passe.
// Pour l'instant ces fonctions simulent le serveur.
class AuthService {
  // Compte de test (à supprimer quand le back end sera branché).
  static const String demoEmail = 'ali.abidi@onee.ma';
  static const String demoPassword = '123456';

  // Connecte l'agent. Renvoie true si l'e-mail et le mot de passe sont bons.
  // Plus tard : envoyer l'e-mail et le mot de passe au serveur.
  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500)); // serveur simulé
    return email.trim().toLowerCase() == demoEmail && password == demoPassword;
  }

  // Déconnecte l'agent.
  // Plus tard : supprimer le jeton de connexion.
  static Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}