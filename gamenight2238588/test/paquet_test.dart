import 'package:flutter_test/flutter_test.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/utils/paquet.dart';

void main() {
  final paquet = creerPaquet();

  test("Toutes les cartes sont dictinctes (un id unique chacune)", () {
    final ids = paquet.map((carte) => carte.id).toSet();

    expect(ids.length, paquet.length);
  });

  test("Le paquet contient des cartes spéciales", () {
    expect(paquet.any((carte) => carte.type == TypeCarte.volOrgane), true);
    expect(paquet.any((carte) => carte.type == TypeCarte.mutation), true);
    expect(paquet.any((carte) => carte.type == TypeCarte.refus), true);
  });
}