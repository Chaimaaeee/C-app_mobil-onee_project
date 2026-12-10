// Modèle : une division et les services qu'elle contient.
class Division {
  final String nom; // ex : "Division Ressources"
  final List<String> services; // ex : ["Services RH"]

  const Division({required this.nom, required this.services});

  // Crée une copie de la division avec un nom et/ou des services modifiés.
  Division copyWith({String? nom, List<String>? services}) {
    return Division(nom: nom ?? this.nom, services: services ?? this.services);
  }
}