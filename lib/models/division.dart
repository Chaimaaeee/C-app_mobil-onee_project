
class Division {
  final int id;
  final String nom;
  final List<ServiceStructure> services;

  const Division({
    required this.id,
    required this.nom,
    required this.services,
  });

  factory Division.fromJson(Map<String, dynamic> json) {
    final servicesJson = json['services'] as List<dynamic>? ?? [];

    return Division(
      id: (json['id'] as num).toInt(),
      nom: json['nom_division']?.toString() ?? '',
      services: servicesJson.map((item) {
        return ServiceStructure.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList(),
    );
  }

  Division copyWith({
    int? id,
    String? nom,
    List<ServiceStructure>? services,
  }) {
    return Division(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      services: services ?? this.services,
    );
  }
}

class ServiceStructure {
  final int id;
  final String nom;
  final int divisionId;

  const ServiceStructure({
    required this.id,
    required this.nom,
    required this.divisionId,
  });

  factory ServiceStructure.fromJson(Map<String, dynamic> json) {
    return ServiceStructure(
      id: (json['id'] as num).toInt(),
      nom: json['nom_service']?.toString() ?? '',
      divisionId: (json['division_id'] as num).toInt(),
    );
  }
}
