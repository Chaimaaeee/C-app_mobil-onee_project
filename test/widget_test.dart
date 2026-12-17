import 'package:flutter_test/flutter_test.dart';
import 'package:onee_project/main.dart';
import 'package:onee_project/screens/log/login_screen.dart';
import 'package:onee_project/services/request_service.dart';
import 'package:onee_project/models/request_item.dart';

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
    expect(item.motif, 'Solde');
  });
}
