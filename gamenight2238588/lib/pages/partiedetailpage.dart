import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/historiquepage.dart';
import 'package:gamenight2238588/pages/misenpage.dart';
import 'package:gamenight2238588/pages/pucejoueur.dart';

class PartieDetailPage extends StatelessWidget {
  final String code;
  const PartieDetailPage({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    final salle = FirebaseFirestore.instance.collection('rooms').doc(code);

    return MiseEnPage(
      titre: 'Partie $code',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Bloc(
                titre: 'Résumé',
                child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: salle.snapshots(),
                  builder: (context, s) {
                    final data = s.data?.data();
                    if (data == null) {
                      return const _Texte('Chargement...');
                    }
                    final gagnant = data['gagnant'] as String?;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Texte('État : ${libelleEtat(data['etat'] as String?)}'),
                        _Texte(
                          'Créée le : ${formatDate(data['creeLe'] as Timestamp?)}',
                        ),
                        _Texte('Jeu : ${data['jeu'] ?? 'PatientZero'}'),
                        if (gagnant != null) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Text('🏆 '),
                              PuceJoueur(key: ValueKey(gagnant), uid: gagnant),
                            ],
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              _Bloc(
                titre: 'Pointage',
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: salle.collection('pointage').snapshots(),
                  builder: (context, s) {
                    final docs = [...?s.data?.docs];
                    if (docs.isEmpty) {
                      return const _Texte('Aucun point enregistré');
                    }
                    docs.sort(
                      (a, b) => ((b.data()['points'] as num?) ?? 0).compareTo(
                        (a.data()['points'] as num?) ?? 0,
                      ),
                    );
                    return Column(
                      children: [
                        for (final d in docs)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                PuceJoueur(key: ValueKey(d.id), uid: d.id),
                                const Spacer(),
                                Text(
                                  '${d.data()['points'] ?? 0} pts',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              _Bloc(
                titre: 'Joueurs (roster)',
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: salle
                      .collection('joueurs')
                      .orderBy('arriveLe')
                      .snapshots(),
                  builder: (context, s) {
                    final docs = s.data?.docs ?? [];
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final d in docs)
                          PuceJoueur(key: ValueKey(d.id), uid: d.id),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              _Bloc(
                titre: 'Journal',
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: salle.collection('journal').orderBy('date').snapshots(),
                  builder: (context, s) {
                    final docs = s.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return const _Texte('Journal vide');
                    }
                    return Column(
                      children: [
                        for (final d in docs) _LigneJournal(data: d.data()),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _decrire(Map<String, dynamic> j) {
  switch (j['type']) {
    case 'arrivee':
      return 'Arrivée d\'un joueur';
    case 'debut_partie':
      return 'Début de la partie';
    case 'fin_partie':
      return 'Fin de la partie';
    case 'partie_abandonnee':
      return 'Partie abandonnée par l\'hôte';
    case 'action':
      switch (j['action']) {
        case 'defausser':
          return 'Défausse une carte';
        case 'poser':
          return 'Pose un organe';
        case 'piger':
          return 'Pige une carte';
        case 'voler':
          return 'Vole un organe';
        case 'virus':
          return 'Joue un virus';
        case 'medicament':
          return 'Joue un médicament';
        case 'joueur_saute':
          return 'Tour sauté (déconnecté)';
        case 'guerison':
          return 'Joue une guérison totale';
        case 'pige_aleatoire':
          return 'Prend une carte au hasards';
        case 'echange_mains':
          return 'Échange ta main';
        case 'mutation':
          return 'Joue une mutation';
        case 'refus':
          return 'Refuse une attaque';
      }
      return 'Action';
  }
  return '${j['type']}';
}

class _LigneJournal extends StatelessWidget {
  final Map<String, dynamic> data;
  const _LigneJournal({required this.data});

  @override
  Widget build(BuildContext context) {
    final uid = (data['uid'] ?? data['premierJoueur'] ?? data['gagnant'])
        as String?;
    final date = data['date'] as Timestamp?;
    final t = date?.toDate().toLocal();
    String deux(int n) => n.toString().padLeft(2, '0');
    final heure = t == null
        ? ''
        : '${deux(t.hour)}:${deux(t.minute)}:${deux(t.second)}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              heure,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              _decrire(data),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          if (uid != null)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: PuceJoueur(key: ValueKey(uid), uid: uid),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bloc extends StatelessWidget {
  final String titre;
  final Widget child;
  const _Bloc({required this.titre, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _Texte extends StatelessWidget {
  final String texte;
  const _Texte(this.texte);

  @override
  Widget build(BuildContext context) {
    return Text(texte, style: const TextStyle(color: Colors.white70));
  }
}