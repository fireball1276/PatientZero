import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gamenight2238588/utils/distribution.dart';
import 'package:gamenight2238588/utils/paquet.dart';
import 'package:gamenight2238588/utils/reglesjeu.dart';

class PartieService {
  final _db = FirebaseFirestore.instance;

  Future<void> demarrer(String code) async {
    final salle = _db.collection('rooms').doc(code);
    final roster = await salle.collection('joueurs').orderBy('arriveLe').get();
    final uids = roster.docs.map((d) => d.id).toList();

    if(uids.length < 2 || uids.length > 4) {
      throw Exception('Il faut entre 2 et 4 joueurs');
    }

    final donne = distribuer(uids, creerPaquet(), cartesParJoueur: maxMain);
    final premier = (List.of(uids)..shuffle()).first;

    final lot1 = _db.batch();
    for(final uid in uids) {
      lot1.set(salle.collection('mains').doc(uid), {'cartes': donne.mains[uid]!.map((c) => c.toJson()).toList()});
      lot1.set(salle.collection('pointage').doc(uid), {'points': 0});
    }
    lot1.set(salle.collection('prive').doc('pioche'), {'cartes': donne.pioche.map((c) => c.toJson()).toList()});
    await lot1.commit();

    final lot2 = _db.batch();
    for(final d in roster.docs) {
      lot2.set(salle.collection('journal').doc(), {
        'type': 'arrivee',
        'uid': d.id,
        'date': d.data()['arriveLe'] ?? FieldValue.serverTimestamp()
      });
    }
    lot2.set(salle.collection('journal').doc(), {
      'type': 'debut_partie',
      'premierJoueur': premier,
      'date': FieldValue.serverTimestamp()
    });
    lot2.update(salle, {
      'etat': 'en_cours',
      'ordre': uids,
      'joueurActif': premier,
      'tour': 1,
      'defausse': [],
      'nbPioche': donne.pioche.length,
      'nbCartes': {for(final uid in uids) uid: donne.mains[uid]!.length},
      'plateaux': {for(final uid in uids) uid: []}
    });
    await lot2.commit();
  }
}