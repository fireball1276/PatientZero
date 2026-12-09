import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/misenpage.dart';
import 'package:gamenight2238588/pages/partiedetailpage.dart';
import 'package:gamenight2238588/pages/pucejoueur.dart';

const _etatsAffiches = ['terminee', 'abandonnee', 'en_cours'];

String formatDate(Timestamp? timestamp) {
  if (timestamp == null) {
    return '';
  }
  final d = timestamp.toDate().toLocal();
  String deux(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${deux(d.month)}-${deux(d.day)} ${deux(d.hour)}:${deux(d.minute)}';
}

String libelleEtat(String? etat) {
  switch (etat) {
    case 'terminee':
      return 'Terminée';
    case 'abandonnee':
      return 'Abandonnée';
    case 'en_cours':
      return 'En cours';
    default:
      return 'En attente';
  }
}

class HistoriquePage extends StatelessWidget {
  const HistoriquePage({super.key});

  @override
  Widget build(BuildContext context) {
    final flux = FirebaseFirestore.instance
        .collection('rooms')
        .orderBy('creeLe', descending: true)
        .snapshots();

    return MiseEnPage(
      titre: 'Historique',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: flux,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Impossible de charger les parties',
                style: TextStyle(color: Colors.white),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // Seules les parties démarrées font partie de l'historique
          final docs = snapshot.data!.docs
              .where((d) => _etatsAffiches.contains(d.data()['etat']))
              .toList();

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Aucune partie pour le moment',
                style: TextStyle(color: Colors.white70, fontSize: 18),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final d = docs[i];
                  final data = d.data();
                  final gagnant = data['gagnant'] as String?;

                  return Material(
                    color: const Color(0x33000000),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PartieDetailPage(code: d.id),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Partie ${d.id}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  libelleEtat(data['etat'] as String?),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatDate(data['creeLe'] as Timestamp?),
                              style: const TextStyle(color: Colors.white54),
                            ),
                            if (gagnant != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Text(
                                    '🏆 ',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  PuceJoueur(
                                    key: ValueKey(gagnant),
                                    uid: gagnant,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}