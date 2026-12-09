import 'package:gamenight2238588/modeles/cartemodele.dart';

class Distribution {
  final Map<String, List<CarteModele>> mains;
  final List<CarteModele> pioche;
  const Distribution(this.mains, this.pioche);
}

Distribution distribuer(List<String> uids, List<CarteModele> paquet, {int cartesParJoueur = 5}) {
  final pioche = List<CarteModele>.of(paquet);
  final mains = <String, List<CarteModele>>{};
  for(final uid in uids) {
    mains[uid] = [
      for (var i = 0; i < cartesParJoueur; i++) pioche.removeLast()
    ];
  }
  return Distribution(mains, pioche); 
}