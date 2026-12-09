import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/modeles/echomessage_modele.dart';
import 'package:gamenight2238588/modeles/organe_en_jeu.dart';
import 'package:gamenight2238588/services/arbitreservice.dart';
import 'package:gamenight2238588/services/echoroom_service.dart';

class PartieProvider extends ChangeNotifier {
  final String code;
  final String monUid = FirebaseAuth.instance.currentUser!.uid;
  String? _echoId;
  int _tour = 0;
  bool _envoiEnCours = false;
  final _echo = EchoroomService();
  String? _masterUid;
  ArbitreService? _arbitre;
  Map<String, int> _points = {};

  late final StreamSubscription _abonnementSalle;
  late final StreamSubscription _abonnementMain;
  late final StreamSubscription _abonnementPointage;
  StreamSubscription<EchomessageModele>? _abonnementEcho;

  bool _pret = false;
  String? _erreur;
  List<String> _ordre = [];
  String? _joueurActif;
  int _nbPioche = 0;
  Map<String, int> _nbCartes = {};
  List<CarteModele> _defausse = [];
  Map<String, List<OrganeEnJeu>> _plateaux = {};
  List<CarteModele> _maMain = [];
  String? _etat;
  String? _gagnant;
  String? _messageRefus;
  Map<String, dynamic>? _enAttente;

  PartieProvider(this.code) {
    final salle = FirebaseFirestore.instance.collection('rooms').doc(code);
    _abonnementSalle = salle.snapshots().listen(_surSalle, onError: _surErreur);
    _abonnementMain = salle
        .collection('mains')
        .doc(monUid)
        .snapshots()
        .listen(_surMain, onError: _surErreur);
    _abonnementPointage = salle
        .collection('pointage')
        .snapshots()
        .listen(_surPointage, onError: _surErreur);
  }

  // Getters
  bool get pret {
    return _pret;
  }

  String? get erreur {
    return _erreur;
  }

  List<String> get ordre {
    return _ordre;
  }

  String? get joueurActif {
    return _joueurActif;
  }

  bool get estMonTour {
    return _joueurActif == monUid;
  }

  int get nbPioche {
    return _nbPioche;
  }

  List<CarteModele> get defausse {
    return _defausse;
  }

  List<CarteModele> get maMain {
    return _maMain;
  }

  List<OrganeEnJeu> plateauDe(String uid) {
    return _plateaux[uid] ?? [];
  }

  bool get envoiEnCours {
    return _envoiEnCours;
  }

  String? get etat {
    return _etat;
  }

  bool get estMaitre {
    return _masterUid == monUid;
  }

  String? get gagnant {
    return _gagnant;
  }

  bool get estTerminee {
    return _etat == 'terminee';
  }

  String? get messageRefus {
    return _messageRefus;
  }

  Map<String, dynamic>? get enAttente {
    return _enAttente;
  }

  void messageRefusVu() {
    _messageRefus = null;
  }

  int pointsDe(String uid) => _points[uid] ?? 0;

  void _surPointage(QuerySnapshot<Map<String, dynamic>> snap) {
    _points = {
      for (final d in snap.docs)
        d.id: (d.data()['points'] as num?)?.toInt() ?? 0,
    };
    notifyListeners();
  }

  List<String> get classement {
    final uids = List<String>.of(_ordre);
    uids.sort((a, b) {
      if (a == _gagnant) return -1;
      if (b == _gagnant) return 1;
      final parPoints = pointsDe(b).compareTo(pointsDe(a));
      if (parPoints != 0) return parPoints;
      final sainsA = plateauDe(a).where((o) => o.compte).length;
      final sainsB = plateauDe(b).where((o) => o.compte).length;
      return sainsB.compareTo(sainsA);
    });
    return uids;
  }

  int nbCartesDe(String uid) =>
      uid == monUid ? _maMain.length : (_nbCartes[uid] ?? 0);

  // Les adversaires dans l'ordre du tour, en commençant après moi
  List<String> get adversaires {
    final i = _ordre.indexOf(monUid);
    if (i < 0) {
      return _ordre.where((u) => u != monUid).toList();
    }
    return [..._ordre.sublist(i + 1), ..._ordre.sublist(0, i)];
  }

  void _surSalle(DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data();
    if (data == null) {
      _erreur = "La salle n'existe plus";
      notifyListeners();
      return;
    }

    _ordre = List<String>.from(data['ordre'] as List? ?? []);
    _joueurActif = data['joueurActif'] as String?;
    _nbPioche = (data['nbPioche'] as num?)?.toInt() ?? 0;
    _nbCartes = (data['nbCartes'] as Map? ?? {}).map(
      (uid, n) => MapEntry(uid as String, (n as num).toInt()),
    );
    _defausse = [
      for (final c in (data['defausse'] as List? ?? []))
        CarteModele.fromJson(Map<String, dynamic>.from(c as Map)),
    ];
    _plateaux = (data['plateaux'] as Map? ?? {}).map(
      (uid, organes) => MapEntry(uid as String, [
        for (final o in (organes as List))
          OrganeEnJeu.fromJson(Map<String, dynamic>.from(o as Map)),
      ]),
    );
    _echoId = data['echoId'] as String?;
    _tour = (data['tour'] as num?)?.toInt() ?? 0;
    _masterUid = data['masterUid'] as String?;
    _etat = data['etat'] as String?;
    _gagnant = data['gagnant'] as String?;
    _enAttente = (data['enAttente'] as Map?)?.cast<String, dynamic>();
    if (_masterUid == monUid && _arbitre == null) {
      _arbitre = ArbitreService(code)..demarrer();
    }

    if (_echoId != null && _abonnementEcho == null) {
      _ecouterRefus(_echoId!);
    }

    _pret = true;
    _erreur = null;
    notifyListeners();
  }

  void _surMain(DocumentSnapshot<Map<String, dynamic>> snap) {
    _maMain = [
      for (final c in (snap.data()?['cartes'] as List? ?? []))
        CarteModele.fromJson(Map<String, dynamic>.from(c as Map)),
    ];
    notifyListeners();
  }

  void _surErreur(Object e) {
    debugPrint('Erreur partie : $e');
    _erreur = 'Impossible de lire la partie';
    notifyListeners();
  }

  void _ecouterRefus(String echoId) {
    _abonnementEcho = _echo.ecouter(echoId).listen((m) {
      if (m.text != 'refus' || m.data?['uid'] != monUid) {
        return;
      }
      _messageRefus = m.data?['message'] as String?;
      notifyListeners();
    }, onError: (e) => debugPrint('Écoute refus : $e'));
  }

  Future<void> refuser() {
    return _envoyerDemande({'action': 'refuser'});
  }

  Future<void> accepter() {
    return _envoyerDemande({'action': 'accepter'});
  }

  Future<void> _envoyerDemande(Map<String, dynamic> data) async {
    final echoId = _echoId;
    if (echoId == null) {
      throw Exception('Salle introuvable');
    }
    if (_envoiEnCours) {
      return;
    }
    _envoiEnCours = true;
    notifyListeners();
    try {
      await _echo.envoyer(
        echoId,
        user: monUid,
        text: 'demande',
        data: {...data, 'tour': _tour},
      );
    } finally {
      _envoiEnCours = false;
      notifyListeners();
    }
  }

  Future<void> defausser(int carteId) {
    return _envoyerDemande({'action': 'defausser', 'carteId': carteId});
  }

  Future<void> poserOrgane(int carteId) {
    return _envoyerDemande({'action': 'poser', 'carteId': carteId});
  }

  Future<void> piger() {
    return _envoyerDemande({'action': 'piger'});
  }

  Future<void> voler({
    required int carteId,
    required int carteId2,
    required String cibleUid,
    required Couleur couleurOrgane,
  }) {
    return _envoyerDemande({
      'action': 'voler',
      'carteId': carteId,
      'carteId2': carteId2,
      'cibleUid': cibleUid,
      'couleurOrgane': couleurOrgane.name,
    });
  }

  Future<void> poserVirus(int carteId, String cibleUid) {
    return _envoyerDemande({
      'action': 'virus',
      'carteId': carteId,
      'cibleUid': cibleUid,
    });
  }

  Future<void> poserMedicament(int carteId) {
    return _envoyerDemande({'action': 'medicament', 'carteId': carteId});
  }

  Future<void> guerisonTotale(int carteId, Couleur couleur) {
    return _envoyerDemande({
      'action': 'guerison',
      'carteId': carteId,
      'couleurOrgane': couleur.name,
    });
  }

  Future<void> pigeAleatoire(int carteId, String cibleUid) {
    return _envoyerDemande({
      'action': 'pige_aleatoire',
      'carteId': carteId,
      'cibleUid': cibleUid,
    });
  }

  Future<void> echangeMains(int carteId, String cibleUid) {
    return _envoyerDemande({
      'action': 'echange_mains',
      'carteId': carteId,
      'cibleUid': cibleUid,
    });
  }

  Future<void> muter(
    int carteId,
    TypeCarte typeCible, {
    Couleur? couleur,
    String? cibleUid,
    Couleur? couleurOrgane,
  }) {
    return _envoyerDemande({
      'action': 'mutation',
      'carteId': carteId,
      'typeCible': typeCible.name,
      'couleur': couleur?.name,
      'cibleUid': cibleUid,
      'couleurOrgane': couleurOrgane?.name,
    });
  }

  Future<void> quitter() async {
    final salle = FirebaseFirestore.instance.collection('rooms').doc(code);
    try {
      if (estMaitre) {
        if (_etat == 'en_cours') {
          final lot = FirebaseFirestore.instance.batch();
          lot.update(salle, {'etat': 'abandonnee'});
          lot.set(salle.collection('journal').doc(), {
            'type': 'partie_abandonnee',
            'uid': monUid,
            'date': FieldValue.serverTimestamp(),
          });
          await lot.commit();
        }
      } else {
        await salle.collection('joueurs').doc(monUid).update({
          'connecte': false,
        });
      }
    } catch (e) {
      debugPrint('Erreur en quittant : $e');
    }
  }

  @override
  void dispose() {
    _abonnementSalle.cancel();
    _abonnementMain.cancel();
    _abonnementPointage.cancel();
    _abonnementEcho?.cancel();
    _arbitre?.arreter();
    super.dispose();
  }
}
