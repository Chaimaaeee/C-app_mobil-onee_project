import 'package:flutter_test/flutter_test.dart';
import 'package:onee_project/main.dart';
import 'package:onee_project/screens/log/login_screen.dart';
import 'package:onee_project/services/request_service.dart';
import 'package:onee_project/models/request_item.dart';
import 'package:onee_project/models/smc/smc_mission_request.dart';
import 'package:onee_project/services/smc/mission_request_service.dart';

void main() {
  testWidgets('Le démarrage présente la connexion', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  test('La date de congé reste calendaire et le refus est visible', () {
    final item = RequestService.parse({
      'type_demande': 'conge',
      'statut_demande': 'refusee',
      'motif_refus': 'Solde',
      'conge': {
        'date_debut': '2027-01-01T00:00:00Z',
        'date_fin': '2027-01-03T00:00:00Z',
        'type_conge': 'Annuel',
      },
    });
    expect(item.status, RequestStatus.refusee);
    expect(item.jours, 3);
    expect(item.motifRefus, 'Solde');
  });
  test('Une mission avec véhicule attend la décision SMC', () {
    final row = <String, dynamic>{
      'statut_demande': 'validee',
      'mission': <String, dynamic>{
        'type_transport': 'Véhicule de service',
        'statut_affectation': 'en_attente',
      },
    };
    expect(RequestService.effectiveStatus(row), RequestStatus.validee);
    final pending = RequestService.parse({
      'id': 1, 'type_demande': 'mission', 'statut_demande': 'validee',
      'mission': {...row['mission'], 'ville_destination': 'Rabat', 'date_aller': '2027-01-05'},
    });
    expect(pending.awaitingSmc, isTrue);
    expect(pending.hasPdf, isFalse);
    row['mission']['statut_affectation'] = 'affectee';
    expect(RequestService.effectiveStatus(row), RequestStatus.validee);
    row['mission']['statut_affectation'] = 'refusee';
    expect(RequestService.effectiveStatus(row), RequestStatus.refusee);
  });

  test('Le regroupement nécessite même trajet et même semaine ISO', () {
    SmcMissionRequest mission(int id, DateTime date, String trajet) =>
        SmcMissionRequest(id: id, agentName: 'Agent', matricule: '$id',
          objet: 'Visite', trajet: trajet, dateAller: date,
          dateRetour: date, observations: '');
    final a = mission(1, DateTime(2027, 1, 5), 'Nador → Rabat');
    expect(MissionRequestService.compatible(a, mission(2, DateTime(2027, 1, 7), 'nador → rabat')), isTrue);
    expect(MissionRequestService.compatible(a, mission(3, DateTime(2027, 1, 12), 'Nador → Rabat')), isFalse);
    expect(MissionRequestService.compatible(a, mission(4, DateTime(2027, 1, 7), 'Nador → Fès')), isFalse);
    expect(SmcMissionFilter.refusees.accepts(SmcMissionStatus.refusee), isTrue);
  });
}
