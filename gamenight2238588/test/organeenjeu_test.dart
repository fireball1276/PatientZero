import 'package:flutter_test/flutter_test.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/modeles/organe_en_jeu.dart';

void main() {
  const organe = CarteModele(id: 1, type: TypeCarte.organe, couleur: Couleur.rouge);
  const virus = CarteModele(id: 2, type: TypeCarte.virus, couleur: Couleur.rouge);

  test("Les trois état d'un organe", () {
    expect(const OrganeEnJeu(carte: organe).etat, EtatOrgane.sain);
    expect(const OrganeEnJeu(carte: organe, virus: virus).etat, EtatOrgane.infecte);
    expect(const OrganeEnJeu(carte: organe, immunise: true).etat, EtatOrgane.immunise);
  });
  
  test("Il faut un organe soit sain ou immunisé pour gagner", () {
    expect(const OrganeEnJeu(carte: organe).compte, true);
    expect(const OrganeEnJeu(carte: organe, virus: virus).compte, false);
    expect(const OrganeEnJeu(carte: organe, immunise: true).compte, true);
  });
}