
import 'user_role.dart';

class AppUser {
  final int? agentId;
  final int? divisionId;
  final int? serviceId;
  final int? responsableId;

  final String matricule;
  final String nom;
  final String prenom;

  final UserRole role;

  final String service;
  final String division;
  final String responsable;

  final String situation;
  final int soldeConge;
  final String telephone;
  final String adresse;
  final String direction;

  final String email;
  final String? emailResponsable;

  const AppUser({
    this.agentId,
    this.divisionId,
    this.serviceId,
    this.responsableId,
    required this.matricule,
    required this.nom,
    this.prenom = '',
    required this.role,
    required this.service,
    required this.division,
    required this.responsable,
    required this.situation,
    required this.soldeConge,
    required this.telephone,
    this.adresse = '',
    this.direction = '',
    required this.email,
    this.emailResponsable,
  });

  bool get isManagerAccountOnly =>
      role == UserRole.directeur;

  bool get isChef =>
      role == UserRole.chefDivision ||
      role == UserRole.chefService;

  String get nomComplet => '$prenom $nom'.trim();

  String get initiales {
    final mots = nomComplet
        .trim()
        .split(' ')
        .where((m) => m.isNotEmpty)
        .toList();

    if (mots.isEmpty) return '?';

    if (mots.length == 1) {
      return mots[0][0].toUpperCase();
    }

    return (
      mots[0][0] + mots[1][0]
    ).toUpperCase();
  }

  String get roleLabel => role.shortLabel;

  AppUser copyWith({
    int? divisionId,
    int? serviceId,
    int? responsableId,
    String? division,
    String? service,
    String? responsable,
  }) {
    return AppUser(
      agentId: agentId,
      divisionId: divisionId ?? this.divisionId,
      serviceId: serviceId ?? this.serviceId,
      responsableId: responsableId ?? this.responsableId,
      matricule: matricule,
      nom: nom,
      prenom: prenom,
      role: role,
      service: service ?? this.service,
      division: division ?? this.division,
      responsable: responsable ?? this.responsable,
      situation: situation,
      soldeConge: soldeConge,
      telephone: telephone,
      adresse: adresse,
      direction: direction,
      email: email,
      emailResponsable: emailResponsable,
    );
  }
}
