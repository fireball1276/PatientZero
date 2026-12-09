import 'package:flutter_test/flutter_test.dart';
import 'package:gamenight2238588/utils/distribution.dart';
import 'package:gamenight2238588/utils/paquet.dart';

void main() {
  final paquet = creerPaquet();
  test("Chaque joueur recois 5 cartes par défaut", () {
    final joueurs = ['J1', 'J2', 'J3'];
    final donne = distribuer(joueurs, paquet);
    
    for(final joueur in joueurs) {
      expect(donne.mains[joueur]!.length, 5);
    }
    
    // -15 carte déjà distribuer
    expect(donne.pioche.length, paquet.length - 15);
  });

  test('Aucune carte n\'est donnée deux fois', () {
    final joueurs = ['J1', 'J2', 'J3', 'J4'];
    final donne = distribuer(joueurs, paquet);

    final ids = [
      for (final main in donne.mains.values) {
        ...main.map((c) => c.id),
        ...donne.pioche.map((c) => c.id)
      }
    ];
    
    expect(ids.toSet().length, ids.length);
  });
}