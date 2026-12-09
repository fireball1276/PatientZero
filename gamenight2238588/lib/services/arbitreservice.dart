import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/modeles/echomessage_modele.dart';
import 'package:gamenight2238588/modeles/organe_en_jeu.dart';
import 'package:gamenight2238588/services/echoroom_service.dart';
import 'package:gamenight2238588/utils/reglesjeu.dart';

class _Attente {
  final ActionJeu action;
  final EtatPartie apres;
  final String cibleUid;
  final String nom;
  final Timer timer;
  _Attente(this.action, this.apres, this.cibleUid, this.nom, this.timer);
}

class ArbitreService {
  final String code;
  ArbitreService(this.code);

  final _db = FirebaseFirestore.instance;
  final _echo = EchoroomService();

  // Une file de tâches
  final List<Future<void> Function()> _file = [];
  StreamSubscription<EchomessageModele>? _abonnementEcho;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _abonnementRoster;
  Set<String> _deconnectes = {};
  bool _occupe = false;
  _Attente? _enAttente;

  DocumentReference<Map<String, dynamic>> get _salle =>
      _db.collection('rooms').doc(code);

  bool _arrete = false;

  Future<void> demarrer() async {
    final snap = await _salle.get();
    final echoId = snap.data()?['echoId'] as String?;
    if (echoId == null) {
      return;
    }

    _connecterEcho(echoId);
    _abonnementRoster = _salle
        .collection('joueurs')
        .snapshots()
        .listen(_surRoster, onError: (e) => debugPrint('Arbitre roster : $e'));
  }

  void _connecterEcho(String echoId) {
    if (_arrete) return;
    _abonnementEcho?.cancel();
    _abonnementEcho = _echo
        .ecouter(echoId)
        .listen(
          _recevoir,
          onError: (e) {
            debugPrint('Arbitre echo erreur (reconnexion...) : $e');
            _replanifierEcho(echoId);
          },
          onDone: () {
            debugPrint('Arbitre echo fermé par le serveur (reconnexion...)');
            _replanifierEcho(echoId);
          },
          cancelOnError: true,
        );
  }

  void _replanifierEcho(String echoId) {
    if (_arrete) return;
    Future.delayed(
      const Duration(milliseconds: 500),
      () => _connecterEcho(echoId),
    );
  }

  void arreter() {
    _arrete = true;
    _enAttente?.timer.cancel();
    _abonnementEcho?.cancel();
    _abonnementRoster?.cancel();
  }

  void _ajouter(Future<void> Function() tache) {
    _file.add(tache);
    _traiterFile();
  }

  void _recevoir(EchomessageModele m) {
    if (m.text != 'demande' || m.data == null) {
      return;
    }
    _ajouter(() => _traiter(m));
  }

  // Le roster a changé
  void _surRoster(QuerySnapshot<Map<String, dynamic>> snap) {
    _deconnectes = {
      for (final d in snap.docs)
        if (d.data()['connecte'] == false) d.id,
    };
    _ajouter(_verifierJoueurActif);
  }

  Future<void> _traiterFile() async {
    if (_occupe) {
      return;
    }
    _occupe = true;
    try {
      while (_file.isNotEmpty) {
        final tache = _file.removeAt(0);
        try {
          await tache();
        } catch (e) {
          debugPrint('Arbitre, tâche ignorée : $e');
        }
      }
    } finally {
      _occupe = false;
    }
  }

  // Passer le tour d'un joueur deconnecte
  Future<void> _verifierJoueurActif() async {
    if (_enAttente != null || _deconnectes.isEmpty) {
      return;
    }
    final avant = await _lireEtat();
    if (avant.gagnant != null ||
        !avant.deconnectes.contains(avant.joueurActif)) {
      return;
    }
    final apres = sauterJoueur(avant);
    await _ecrire(apres, avant.joueurActif, 'joueur_saute');
  }

  Future<void> _traiter(EchomessageModele m) async {
    final d = m.data!;
    final avant = await _lireEtat();
    final ActionJeu? action;

    // Demande périmée
    if (d['tour'] != avant.tour) {
      return;
    }

    final nomAction = d['action'];
    if (nomAction == 'refuser' || nomAction == 'accepter') {
      await _repondre(m.user, nomAction == 'refuser', avant);
      return;
    }
    if (_enAttente != null) {
      return;
    }

    try {
      action = _action(m.user, d);
    } catch (e) {
      debugPrint('Demande illisible : $e');
      await _annoncerRefus(m.user, 'Demande invalide');
      return;
    }
    if (action == null) {
      await _annoncerRefus(m.user, 'Action inconnue');
      return;
    }

    final EtatPartie apres;
    try {
      apres = appliquer(avant, action);
    } on RegleException catch (e) {
      debugPrint('Coup refusé : $e');
      await _annoncerRefus(m.user, e.message);
      return;
    }
    final cible = cibleDe(action);
    final cibleAUnRefus =
        cible != null &&
        !avant.deconnectes.contains(cible) &&
        (avant.mains[cible] ?? []).any((c) => c.type == TypeCarte.refus);

    if (cibleAUnRefus) {
      await _ouvrirFenetre(action, apres, cible, d['action'] as String);
      return;
    }
    await _ecrire(apres, action.uid, d['action'] as String);
  }

  // Pas la carte refus, c'est le refus d'un coup par l'arbitre
  Future<void> _annoncerRefus(String uid, String message) async {
    final echoId = (await _salle.get()).data()?['echoId'] as String?;
    if (echoId == null) {
      return;
    }
    try {
      await _echo.envoyer(
        echoId,
        user: 'arbitre',
        text: 'refus',
        data: {'uid': uid, 'message': message},
      );
    } catch (e) {
      debugPrint('Refus non annoncé : $e');
    }
  }

  String _descriptionAction(ActionJeu actionJeu) {
    switch (actionJeu) {
      case PoserVirus():
        return 'un virus';
      case VolOrgane():
        return 'un vol d\'organe';
      case PigeAleatoire():
        return 'une pige aléatoire';
      case EchangeMains():
        return 'un échange de mains';
      case Mutation():
        return 'une mutation';
      default:
        return 'une carte';
    }
  }

  Future<void> _ouvrirFenetre(
    ActionJeu action,
    EtatPartie apres,
    String cible,
    String nom,
  ) async {
    // +2 seconde pour la latence
    final timer = Timer(const Duration(seconds: dureeFenetreRefus + 2), () {
      _ajouter(() async {
        if (!identical(_enAttente?.action, action)) {
          return;
        }
        _enAttente = null;
        await _ecrire(apres, action.uid, nom);
      });
    });
    _enAttente = _Attente(action, apres, cible, nom, timer);
    await _salle.update({
      'enAttente': {
        'auteurUid': action.uid,
        'cibleUid': cible,
        'carte': _descriptionAction(action),
      },
    });
  }

  Future<void> _repondre(String uid, bool refuse, EtatPartie avant) async {
    final att = _enAttente;
    if (att == null || att.cibleUid != uid) {
      return;
    }
    att.timer.cancel();
    _enAttente = null;

    if (refuse) {
      try {
        final apres = refuser(avant, att.action, uid);
        await _ecrire(apres, uid, 'refus');
        return;
      } on RegleException catch (e) {
        debugPrint('Refus impossible : $e');
      }
    }
    await _ecrire(att.apres, att.action.uid, att.nom);
  }

  ActionJeu? _action(String uid, Map<String, dynamic> d) {
    switch (d['action']) {
      case 'defausser':
        return Defausser(uid, d['carteId'] as int);
      case 'poser':
        return PoserOrgane(uid, d['carteId'] as int);
      case 'piger':
        return Piger(uid);
      case 'voler':
        return VolOrgane(
          uid,
          d['carteId'] as int,
          carteId2: d['carteId2'] as int,
          cibleUid: d['cibleUid'] as String,
          couleurOrgane: Couleur.values.byName(d['couleurOrgane'] as String),
        );
      case 'virus':
        return PoserVirus(
          uid,
          d['carteId'] as int,
          cibleUid: d['cibleUid'] as String,
        );
      case 'medicament':
        return PoserMedicament(uid, d['carteId'] as int);
      case 'guerison':
        return GuerisonTotale(
          uid,
          d['carteId'] as int,
          couleurOrgane: Couleur.values.byName(d['couleurOrgane'] as String),
        );
      case 'pige_aleatoire':
        return PigeAleatoire(
          uid,
          d['carteId'] as int,
          cibleUid: d['cibleUid'] as String,
        );
      case 'echange_mains':
        return EchangeMains(
          uid,
          d['carteId'] as int,
          cibleUid: d['cibleUid'] as String,
        );
      case 'mutation':
        return Mutation(
          uid,
          d['carteId'] as int,
          typeCible: TypeCarte.values.byName(d['typeCible'] as String),
          couleur: d['couleur'] == null
              ? null
              : Couleur.values.byName(d['couleur'] as String),
          cibleUid: d['cibleUid'] as String?,
          couleurOrgane: d['couleurOrgane'] == null
              ? null
              : Couleur.values.byName(d['couleurOrgane'] as String),
        );
    }
    return null;
  }

  List<CarteModele> _cartes(Object? brut) => [
    for (final c in (brut as List? ?? []))
      CarteModele.fromJson(Map<String, dynamic>.from(c as Map)),
  ];

  Future<EtatPartie> _lireEtat() async {
    final data = (await _salle.get()).data()!;
    final ordre = List<String>.from(data['ordre'] as List);

    final mains = <String, List<CarteModele>>{};
    for (final uid in ordre) {
      final m = await _salle.collection('mains').doc(uid).get();
      mains[uid] = _cartes(m.data()?['cartes']);
    }
    final pioche = await _salle.collection('prive').doc('pioche').get();

    final plateaux = (data['plateaux'] as Map? ?? {}).map(
      (uid, organes) => MapEntry(uid as String, [
        for (final o in (organes as List))
          OrganeEnJeu.fromJson(Map<String, dynamic>.from(o as Map)),
      ]),
    );

    final pointage = await _salle.collection('pointage').get();
    final points = {
      for (final ptsDocs in pointage.docs)
        ptsDocs.id: (ptsDocs.data()['points'] as num?)?.toInt() ?? 0,
    };

    return EtatPartie(
      ordre: ordre,
      joueurActif: data['joueurActif'] as String,
      tour: (data['tour'] as num).toInt(),
      mains: mains,
      pioche: _cartes(pioche.data()?['cartes']),
      defausse: _cartes(data['defausse']),
      plateaux: plateaux,
      deconnectes: _deconnectes,
      gagnant: data['gagnant'] as String?,
      points: points,
    );
  }

  Future<void> _ecrire(EtatPartie e, String uid, String nom) async {
    final lot = _db.batch();

    for (final entree in e.mains.entries) {
      lot.set(_salle.collection('mains').doc(entree.key), {
        'cartes': [for (final c in entree.value) c.toJson()],
      });
    }
    lot.set(_salle.collection('prive').doc('pioche'), {
      'cartes': [for (final c in e.pioche) c.toJson()],
    });
    for (final uid in e.ordre) {
      lot.set(_salle.collection('pointage').doc(uid), {
        'points': e.points[uid] ?? 0,
      });
    }
    lot.update(_salle, {
      'joueurActif': e.joueurActif,
      'tour': e.tour,
      'defausse': [for (final c in e.defausse) c.toJson()],
      'nbPioche': e.pioche.length,
      'nbCartes': {for (final m in e.mains.entries) m.key: m.value.length},
      'plateaux': {
        for (final p in e.plateaux.entries)
          p.key: [for (final o in p.value) o.toJson()],
      },
      if (e.gagnant != null) 'gagnant': e.gagnant,
      if (e.gagnant != null) 'etat': 'terminee',
      'enAttente': FieldValue.delete()
    });
    lot.set(_salle.collection('journal').doc(), {
      'type': 'action',
      'action': nom,
      'uid': uid,
      'date': FieldValue.serverTimestamp(),
    });
    if (e.gagnant != null) {
      lot.set(_salle.collection('journal').doc(), {
        'type': 'fin_partie',
        'gagnant': e.gagnant,
        'date': FieldValue.serverTimestamp(),
      });
    }

    await lot.commit();
  }
}
