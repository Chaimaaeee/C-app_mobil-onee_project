
const List<String> transportModes = [
  'Véhicule de service',
  'Véhicule personnel',
  'Transport public',
];


class MissionRequest {
  final String villeDepart;
  final String villeDestination;
  final String objet;
  final DateTime dateAller;
  final DateTime dateRetour;
  final String transport;
  final String description; 

  const MissionRequest({
    required this.villeDepart,
    required this.villeDestination,
    required this.objet,
    required this.dateAller,
    required this.dateRetour,
    required this.transport,
    required this.description,
  });
}