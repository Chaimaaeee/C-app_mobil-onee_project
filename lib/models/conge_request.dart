// Les types de congé proposés dans la liste déroulante.
const List<String> leaveTypes = ['Annuel', 'Maladie', 'Exceptionnel'];

class CongeRequest {
  final String type;
  final int? remplacantId; 
  final DateTime dateDebut;
  final DateTime dateFin;
  final String motif; 

  const CongeRequest({
    required this.type,
    this.remplacantId,
    required this.dateDebut,
    required this.dateFin,
    required this.motif,
  });

  int get nbJours => dateFin.difference(dateDebut).inDays + 1;
}