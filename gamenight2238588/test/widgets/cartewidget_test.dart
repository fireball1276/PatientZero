import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/widgets/cartewidget.dart';

void main() {
  testWidgets('Une carte virus affiche son titre et son icone', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CarteWidget(
            carte: CarteModele(
              id: 1,
              type: TypeCarte.virus,
              couleur: Couleur.rouge
            )
          )
        )
      )
    );

    expect(find.text('Virus'), findsOneWidget);
    expect(find.byIcon(Icons.coronavirus), findsOneWidget);
  });

  testWidgets("Une carte organe affiche son titre et son icone", (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CarteWidget(
            carte: CarteModele(
              id: 2,
              type: TypeCarte.organe,
              couleur: Couleur.bleu
            )
          )
        )
      )
    );

    expect(find.text('Cerveau'), findsOneWidget);
    expect(find.byIcon(Icons.psychology), findsOneWidget);
  });
}