import 'package:gamenight2238588/modeles/cartemodele.dart';

List<CarteModele> creerPaquet() {
  final cartes = <CarteModele>[];
  var id = 0;

  void ajouter(TypeCarte type, int quantite, [Couleur? couleur, SymboleVolOrgane? symbole]) {
    for (var i = 0; i < quantite; i++) {
      cartes.add(CarteModele(id: id++, type: type, couleur: couleur, symbole: symbole));
    }
  }

  for (final c in Couleur.values) {
    ajouter(TypeCarte.organe, 4, c);
    ajouter(TypeCarte.virus, 3, c);
    ajouter(TypeCarte.medicament, 3, c);
  }
  for (final s in SymboleVolOrgane.values) {
    ajouter(TypeCarte.volOrgane, 4, null, s);
  }
  ajouter(TypeCarte.guerisonTotale, 4);
  ajouter(TypeCarte.echangeMains, 4);
  ajouter(TypeCarte.mutation, 4);
  ajouter(TypeCarte.refus, 4);
  ajouter(TypeCarte.pigeAleatoire, 4);

  cartes.shuffle();
  return cartes;
}