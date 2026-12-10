import 'user_role.dart';

// Modèle : un compte utilisateur géré par l'administrateur.
class AppUser {
  final String matricule;
  final String nom;
  final UserRole role;
  final String service;
  final String division;
  final String responsable;
  final String situation; // ex : "Titulaire"
  final int soldeConge; // jours de congé
  final String telephone;
  final String email; // e-mail du compte personnel
  final String? emailResponsable; // e-mail du compte responsable / administrateur

  const AppUser({
    required this.matricule,
    required this.nom,
    required this.role,
    required this.service,
    required this.division,
    required this.responsable,
    required this.situation,
    required this.soldeConge,
    required this.telephone,
    required this.email,
    this.emailResponsable, // seulement pour les chefs et l'administrateur
  });

  // Copie de l'utilisateur avec une autre division et/ou un autre service
  // (utilisé quand on renomme une division ou un service).
  AppUser copyWith({String? division, String? service}) {
    return AppUser(
      matricule: matricule,
      nom: nom,
      role: role,
      service: service ?? this.service,
      division: division ?? this.division,
      responsable: responsable,
      situation: situation,
      soldeConge: soldeConge,
      telephone: telephone,
      email: email,
      emailResponsable: emailResponsable,
    );
  }

  // Initiales : "Adam Sadiki" -> "AS"
  String get initiales {
    final mots = nom.trim().split(' ').where((m) => m.isNotEmpty).toList();
    if (mots.isEmpty) return '?';
    if (mots.length == 1) return mots[0][0].toUpperCase();
    return (mots[0][0] + mots[1][0]).toUpperCase();
  }

  // Vrai pour les deux types de chef.
  bool get isChef =>
      role == UserRole.chefDivision || role == UserRole.chefService;

  // Texte court du badge : Agent, Chef div., Chef serv., Admin...
  String get roleLabel => role.shortLabel;
}