import 'dart:math';

import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/modeles/organe_en_jeu.dart';
import 'package:gamenight2238588/utils/baremepointage.dart';

const int maxMain = 5;
const int dureeFenetreRefus = 10;

class RegleException implements Exception {
  final String message;
  RegleException(this.message);

  @override
  String toString() => message;
}

class EtatPartie {
  final List<String> ordre;
  String joueurActif;
  int tour;
  final Map<String, List<CarteModele>> mains;
  final List<CarteModele> pioche;
  final List<CarteModele> defausse;
  final Map<String, List<OrganeEnJeu>> plateaux;
  final Set<String> deconnectes;
  final Map<String, int> points;
  String? gagnant;

  EtatPartie({
    required this.ordre,
    required this.joueurActif,
    required this.tour,
    required this.mains,
    required this.pioche,
    required this.defausse,
    required this.plateaux,
    Set<String>? deconnectes,
    Map<String, int>? points,
    this.gagnant,
  }) : deconnectes = Set.of(deconnectes ?? <String>{}),
       points = Map.of(points ?? <String, int>{});

  EtatPartie copie() {
    return EtatPartie(
      ordre: List.of(ordre),
      joueurActif: joueurActif,
      tour: tour,
      mains: {for (final e in mains.entries) e.key: List.of(e.value)},
      pioche: List.of(pioche),
      defausse: List.of(defausse),
      plateaux: {for (final e in plateaux.entries) e.key: List.of(e.value)},
      deconnectes: deconnectes,
      points: points,
      gagnant: gagnant,
    );
  }

  void ajouterPoints(String uid, int pts) {
    points[uid] = (points[uid] ?? 0) + pts;
  }
}

class ActionJeu {
  final String uid;
  final int carteId;
  const ActionJeu(this.uid, this.carteId);
}

class Defausser extends ActionJeu {
  const Defausser(super.uid, super.carteId);
}

class PoserOrgane extends ActionJeu {
  const PoserOrgane(super.uid, super.carteId);
}

class Piger extends ActionJeu {
  const Piger(String uid) : super(uid, -1);
}

class VolOrgane extends ActionJeu {
  final int carteId2;
  final String cibleUid;
  final Couleur couleurOrgane;

  const VolOrgane(
    super.uid,
    super.carteId, {
    required this.carteId2,
    required this.cibleUid,
    required this.couleurOrgane,
  });
}

class PoserVirus extends ActionJeu {
  final String cibleUid;
  const PoserVirus(super.uid, super.carteId, {required this.cibleUid});
}

class PoserMedicament extends ActionJeu {
  const PoserMedicament(super.uid, super.carteId);
}

class GuerisonTotale extends ActionJeu {
  final Couleur couleurOrgane;
  const GuerisonTotale(super.uid, super.carteId, {required this.couleurOrgane});
}

class PigeAleatoire extends ActionJeu {
  final String cibleUid;
  const PigeAleatoire(super.uid, super.carteId, {required this.cibleUid});
}

class EchangeMains extends ActionJeu {
  final String cibleUid;
  const EchangeMains(super.uid, super.carteId, {required this.cibleUid});
}

class Mutation extends ActionJeu {
  final TypeCarte typeCible;
  final Couleur? couleur;
  final String? cibleUid;
  final Couleur? couleurOrgane;
  const Mutation(
    super.uid,
    super.carteId, {
    required this.typeCible,
    this.couleur,
    this.cibleUid,
    this.couleurOrgane,
  });
}

String? cibleDe(ActionJeu action) {
  switch (action) {
    case PoserVirus(:final cibleUid):
    case VolOrgane(:final cibleUid):
    case PigeAleatoire(:final cibleUid):
    case EchangeMains(:final cibleUid):
      return cibleUid;
    case Mutation(:final typeCible, :final cibleUid):
      if (typeCible == TypeCarte.virus ||
          typeCible == TypeCarte.pigeAleatoire) {
        return cibleUid;
      }
      return null;
    default:
      return null;
  }
}

EtatPartie appliquer(EtatPartie avant, ActionJeu action) {
  final e = avant.copie();

  if (e.gagnant != null) {
    throw RegleException('La partie est terminée');
  }
  if (action.uid != e.joueurActif) {
    throw RegleException("Ce n'est pas ton tour");
  }

  final main = e.mains[action.uid] ?? [];
  if (action is Piger) {
    if (main.length >= maxMain) {
      throw RegleException('Ta main est pleine : joue ou défausse une carte');
    }
    if (!_piocher(e, action.uid)) {
      throw RegleException('La pioche est vide');
    }
    _tourSuivant(e);
    return e;
  }

  if (action is VolOrgane) {
    _voler(e, action);
    return e;
  }

  final index = main.indexWhere((c) => c.id == action.carteId);
  if (index < 0) {
    throw RegleException("Cette carte n'est pas dans ta main");
  }
  final carte = main[index];

  if (action is Mutation) {
    if (carte.type != TypeCarte.mutation) {
      throw RegleException("Cette carte n'est pas une mutation");
    }
    const typePermis = {
      TypeCarte.organe,
      TypeCarte.virus,
      TypeCarte.medicament,
      TypeCarte.guerisonTotale,
      TypeCarte.pigeAleatoire,
    };
    if (!typePermis.contains(action.typeCible)) {
      throw RegleException('La mutation ne peut pas devenir cette carte');
    }
    final besoinCouleur = const {
      TypeCarte.organe,
      TypeCarte.virus,
      TypeCarte.medicament,
    }.contains(action.typeCible);
    if (besoinCouleur && action.couleur == null) {
      throw RegleException('Choisis une couleur');
    }

    main[index] = CarteModele(
      id: carte.id,
      type: action.typeCible,
      couleur: action.couleur,
    );

    final ActionJeu reelle = switch (action.typeCible) {
      TypeCarte.organe => PoserOrgane(action.uid, carte.id),
      TypeCarte.virus => PoserVirus(
        action.uid,
        carte.id,
        cibleUid: action.cibleUid ?? '',
      ),
      TypeCarte.medicament => PoserMedicament(action.uid, carte.id),
      TypeCarte.guerisonTotale => GuerisonTotale(
        action.uid,
        carte.id,
        couleurOrgane: action.couleurOrgane ?? Couleur.rouge,
      ),
      _ => PigeAleatoire(action.uid, carte.id, cibleUid: action.cibleUid ?? ''),
    };
    return appliquer(e, reelle);
  }

  switch (action) {
    case Defausser():
      main.removeAt(index);
      e.defausse.add(carte);

    case PoserOrgane():
      if (carte.type != TypeCarte.organe) {
        throw RegleException("Cette carte n'est pas un organe");
      }
      final plateau = e.plateaux.putIfAbsent(action.uid, () => []);
      if (plateau.any((o) => o.couleur == carte.couleur)) {
        throw RegleException('Tu as déjà cet organe');
      }
      main.removeAt(index);
      plateau.add(OrganeEnJeu(carte: carte));
      e.ajouterPoints(action.uid, BaremePointage.poserOrgane);

    case PoserVirus():
      final cibleUid = action.cibleUid;
      if (carte.type != TypeCarte.virus) {
        throw RegleException("Cette carte n'est pas un virus");
      }
      if (cibleUid == action.uid || !e.ordre.contains(cibleUid)) {
        throw RegleException('Cible invalide');
      }
      final platCible = e.plateaux[cibleUid] ?? [];
      final iCible = platCible.indexWhere((o) => o.couleur == carte.couleur);
      if (iCible < 0) {
        throw RegleException("Cet adversaire n'a pas cet organe");
      }
      final organeCible = platCible[iCible];
      if (organeCible.etat == EtatOrgane.immunise) {
        throw RegleException('Cet organe est immunisé');
      }
      final virusExistant = organeCible.virus;
      main.removeAt(index);
      if (virusExistant == null) {
        platCible[iCible] = OrganeEnJeu(carte: organeCible.carte, virus: carte);
        e.ajouterPoints(action.uid, BaremePointage.infecter);
      } else {
        platCible.removeAt(iCible);
        e.defausse.addAll([organeCible.carte, virusExistant, carte]);
        e.ajouterPoints(action.uid, BaremePointage.detruire);
      }

    case PoserMedicament():
      if (carte.type != TypeCarte.medicament) {
        throw RegleException("Cette carte n'est pas un médicament");
      }
      final monPlateau = e.plateaux[action.uid] ?? [];
      final iMon = monPlateau.indexWhere((o) => o.couleur == carte.couleur);
      if (iMon < 0) {
        throw RegleException("Tu n'as pas cet organe");
      }
      final monOrgane = monPlateau[iMon];
      if (monOrgane.etat == EtatOrgane.immunise) {
        throw RegleException('Cet organe est déjà immunisé');
      }
      final virusRetire = monOrgane.virus;
      main.removeAt(index);
      if (virusRetire != null) {
        monPlateau[iMon] = OrganeEnJeu(carte: monOrgane.carte);
        e.defausse.addAll([virusRetire, carte]);
        e.ajouterPoints(action.uid, BaremePointage.soigner);
      } else {
        monPlateau[iMon] = OrganeEnJeu(carte: monOrgane.carte, immunise: true);
        e.defausse.add(carte);
        e.ajouterPoints(action.uid, BaremePointage.immuniser);
      }

    case GuerisonTotale():
      if (carte.type != TypeCarte.guerisonTotale) {
        throw RegleException("Cette carte n'est pas une guérison totale");
      }
      final monPlateau = e.plateaux[action.uid] ?? [];
      final iMon = monPlateau.indexWhere(
        (o) => o.couleur == action.couleurOrgane,
      );
      if (iMon < 0) {
        throw RegleException("Tu n'as pas cet organe");
      }
      final organeMalade = monPlateau[iMon];
      final virusRetire = organeMalade.virus;
      if (virusRetire == null) {
        throw RegleException("Cet organe n'est pas infecté");
      }
      main.removeAt(index);
      monPlateau[iMon] = OrganeEnJeu(carte: organeMalade.carte);
      e.defausse.addAll([virusRetire, carte]);
      e.ajouterPoints(action.uid, BaremePointage.guerisonTotale);

    case PigeAleatoire():
      if (carte.type != TypeCarte.pigeAleatoire) {
        throw RegleException("Cette carte n'est pas une pige aléatoire");
      }
      final cibleUid = action.cibleUid;
      if (cibleUid == action.uid || !e.ordre.contains(cibleUid)) {
        throw RegleException('Cible invalide');
      }
      final mainCible = e.mains[cibleUid] ?? [];
      if (mainCible.isEmpty) {
        throw RegleException("Cet adversaire n'a aucune carte");
      }
      main.removeAt(index);
      e.defausse.add(carte);
      final volee = mainCible.removeAt(Random().nextInt(mainCible.length));
      main.add(volee);
      e.ajouterPoints(action.uid, BaremePointage.pigeAleatoire);

    case EchangeMains():
      if (carte.type != TypeCarte.echangeMains) {
        throw RegleException("Cette carte n'est pas un échange de main");
      }
      final cibleMains = action.cibleUid;
      if (cibleMains == action.uid || !e.ordre.contains(cibleMains)) {
        throw RegleException("Cible invalide");
      }
      main.removeAt(index);
      e.defausse.add(carte);
      final miennes = List<CarteModele>.of(main);
      final siennes = List<CarteModele>.of(e.mains[cibleMains] ?? []);
      e.mains[action.uid] = siennes;
      e.mains[cibleMains] = miennes;
      e.ajouterPoints(action.uid, BaremePointage.echangeMains);

    default:
      throw RegleException('Action non supportée');
  }

  // Victoire, sinon on pige 1 carte, puis joueur suivant
  if (_aGagne(e.plateaux[action.uid] ?? [])) {
    e.gagnant = action.uid;
    e.ajouterPoints(action.uid, BaremePointage.victoire);
  } else {
    if (action is! PigeAleatoire && action is! EchangeMains) {
      _piocher(e, action.uid);
    }
    _tourSuivant(e);
  }
  return e;
}

EtatPartie refuser(EtatPartie avant, ActionJeu bloquee, String cibleUid) {
  final e = avant.copie();
  if (e.gagnant != null) {
    throw RegleException('La partie est terminée');
  }

  final mainCible = e.mains[cibleUid] ?? [];
  final indexRefus = mainCible.indexWhere(
    (carteType) => carteType.type == TypeCarte.refus,
  );
  if (indexRefus < 0) {
    throw RegleException("Tu n'as pas de carte Refus");
  }

  final mainAuteur = e.mains[bloquee.uid] ?? [];
  final ids = [bloquee.carteId, if (bloquee is VolOrgane) bloquee.carteId2];
  for (final id in ids) {
    final index = mainAuteur.indexWhere((c) => c.id == id);
    if (index < 0) {
      throw RegleException("La carte de l'attaquant a disparu");
    }
    e.defausse.add(mainAuteur.removeAt(index));
  }

  e.defausse.add(mainCible.removeAt(indexRefus));
  e.ajouterPoints(cibleUid, BaremePointage.refus);

  _piocher(e, bloquee.uid);
  _tourSuivant(e);
  return e;
}

EtatPartie sauterJoueur(EtatPartie avant) {
  final e = avant.copie();
  if (e.gagnant != null) {
    throw RegleException('La partie est terminée');
  }
  _tourSuivant(e);
  return e;
}

bool _aGagne(List<OrganeEnJeu> plateau) =>
    Couleur.values.every((c) => plateau.any((o) => o.couleur == c && o.compte));

void _tourSuivant(EtatPartie etatPartie) {
  for (var i = 0; i < etatPartie.ordre.length; i++) {
    final suivant =
        (etatPartie.ordre.indexOf(etatPartie.joueurActif) + 1) %
        etatPartie.ordre.length;
    etatPartie.joueurActif = etatPartie.ordre[suivant];
    etatPartie.tour++;
    final present = !etatPartie.deconnectes.contains(etatPartie.joueurActif);
    final peutAgir =
        etatPartie.mains[etatPartie.joueurActif]!.isNotEmpty ||
        etatPartie.pioche.isNotEmpty ||
        etatPartie.defausse.isNotEmpty;
    if (present && peutAgir) {
      return;
    }
  }
}

bool _piocher(EtatPartie e, String uid) {
  if (e.pioche.isEmpty && e.defausse.isNotEmpty) {
    e.pioche.addAll(e.defausse..shuffle());
    e.defausse.clear();
  }
  if (e.pioche.isEmpty) {
    return false;
  }
  e.mains[uid]!.add(e.pioche.removeLast());
  return true;
}

void _voler(EtatPartie e, VolOrgane a) {
  final main = e.mains[a.uid]!;

  if (a.carteId == a.carteId2) {
    throw RegleException('Il faut deux cartes différentes');
  }
  final i1 = main.indexWhere((c) => c.id == a.carteId);
  final i2 = main.indexWhere((c) => c.id == a.carteId2);
  if (i1 < 0 || i2 < 0) {
    throw RegleException("Ces cartes ne sont pas dans ta main");
  }
  final c1 = main[i1];
  final c2 = main[i2];
  if (c1.type != TypeCarte.volOrgane || c2.type != TypeCarte.volOrgane) {
    throw RegleException("Ce ne sont pas des cartes de vol d'organe");
  }
  if (c1.symbole == null || c1.symbole != c2.symbole) {
    throw RegleException('Les deux cartes doivent avoir le même symbole');
  }
  if (a.cibleUid == a.uid || !e.ordre.contains(a.cibleUid)) {
    throw RegleException('Cible invalide');
  }

  final platCible = e.plateaux[a.cibleUid] ?? [];
  final j = platCible.indexWhere((o) => o.couleur == a.couleurOrgane);
  if (j < 0) {
    throw RegleException("Cet adversaire n'a pas cet organe");
  }
  if (platCible[j].etat == EtatOrgane.immunise) {
    throw RegleException('Cet organe est immunisé');
  }
  final monPlateau = e.plateaux.putIfAbsent(a.uid, () => []);
  if (monPlateau.any((o) => o.couleur == a.couleurOrgane)) {
    throw RegleException('Tu as déjà cet organe');
  }

  // Tout est valide : on applique
  final organe = platCible.removeAt(j);
  monPlateau.add(organe);
  main.removeWhere((c) => c.id == a.carteId || c.id == a.carteId2);
  e.defausse.addAll([c1, c2]);
  e.ajouterPoints(a.uid, BaremePointage.voler);

  if (_aGagne(monPlateau)) {
    e.gagnant = a.uid;
    e.ajouterPoints(a.uid, BaremePointage.victoire);
  } else {
    _piocher(e, a.uid);
    _tourSuivant(e);
  }
}
