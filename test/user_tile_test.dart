import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onee_project/models/app_user.dart';
import 'package:onee_project/models/user_role.dart';
import 'package:onee_project/widgets/admin/user_tile.dart';

void main() {
  testWidgets(
    'Les deux icônes agissent indépendamment du détail sur écran étroit',
    (tester) async {
      const user = AppUser(
        agentId: 42,
        matricule: 'M42',
        nom: 'Nom très long de démonstration',
        prenom: 'Amine',
        role: UserRole.chefDivision,
        service: 'Service régional',
        division: 'Division',
        responsable: '',
        situation: '',
        soldeConge: 22,
        telephone: '',
        email: 'test@example.org',
      );
      final actions = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 288,
              child: UserTile(
                user: user,
                onTap: () => actions.add('detail'),
                onEdit: () => actions.add('edit'),
                onDelete: () => actions.add('delete'),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Modifier'));
      await tester.tap(find.byTooltip('Supprimer'));
      await tester.tap(find.text(user.nomComplet));
      expect(actions, ['edit', 'delete', 'detail']);
    },
  );
}
