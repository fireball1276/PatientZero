import 'package:flutter_test/flutter_test.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';

void main() {
  test("Une carte spéciale n'a pas de couleur", () {
    const carte = CarteModele(id: 1, type: TypeCarte.refus);

    final copie = CarteModele.fromJson(carte.toJson());

    expect(copie.couleur, isNull);
  });

  test('Carte vol d\'organe garde son symbole', () {
    const carte = CarteModele(id: 2, type: TypeCarte.volOrgane, symbole: SymboleVolOrgane.scalpel);

    final copie = CarteModele.fromJson(carte.toJson());

    expect(copie.symbole, SymboleVolOrgane.scalpel);
  });
}