
class Agent {
  final String nom;
  final String role;
  final String service;
  final String division;
  final String direction;
  final String situation;
  final String email;
  final String telephone;
  final String adresse;
  final int soldeDisponible; 
  final int soldeAnnuel; 

  const Agent({
    required this.nom,
    required this.role,
    required this.service,
    required this.division,
    required this.direction,
    required this.situation,
    required this.email,
    required this.telephone,
    required this.adresse,
    required this.soldeDisponible,
    required this.soldeAnnuel,
  });

  // Les initiales pour l'avatar : "Ali Abidi" -> "AA".
  String get initiales {
    final parts = nom.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  // Crée une copie de l'agent avec un téléphone et/ou une adresse modifiés.
  // (Le reste ne change pas : il est géré par l'administration.)
  Agent copyWith({String? telephone, String? adresse}) {
    return Agent(
      nom: nom,
      role: role,
      service: service,
      division: division,
      direction: direction,
      situation: situation,
      email: email,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      soldeDisponible: soldeDisponible,
      soldeAnnuel: soldeAnnuel,
    );
  }
}