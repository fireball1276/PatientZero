import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gamenight2238588/widgets/tutorielwidget.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> lancerBouton(
    WidgetTester tester,
    Future<void> Function(BuildContext) action,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => action(context),
              child: const Text('Lancer'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> cliquer(WidgetTester tester, String texte) async {
    await tester.tap(find.text(texte));
    await tester.pumpAndSettle();
  }

  testWidgets('Navigation dans le tutoriel', (tester) async {
    await lancerBouton(tester, ouvrirTutoriel);

    await cliquer(tester, 'Lancer');
    expect(find.text('But du jeu'), findsOneWidget);

    await cliquer(tester, 'Suivant');
    expect(find.text('Pendant ton tour'), findsOneWidget);

    await cliquer(tester, 'Précédent');
    expect(find.text('But du jeu'), findsOneWidget);

    await cliquer(tester, 'Passer');
    expect(find.text('But du jeu'), findsNothing);
  });

  testWidgets('Ouverture automatique uniquement la première fois', (tester) async {
    await lancerBouton(tester, tutorielPremiereFois);

    await cliquer(tester, 'Lancer');
    expect(find.text('But du jeu'), findsOneWidget);

    await cliquer(tester, 'Passer');

    await cliquer(tester, 'Lancer');
    expect(find.text('But du jeu'), findsNothing);
  });
}
