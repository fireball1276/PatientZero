import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gamenight2238588/pages/jeupage.dart';
import 'package:gamenight2238588/pages/misenpage.dart';
import 'package:gamenight2238588/pages/pucejoueur.dart';
import 'package:gamenight2238588/services/partieservice.dart';
import 'package:qr_flutter/qr_flutter.dart';

const int _minJoueurs = 2;
const Color _violet = Color(0xFF7C4DFF);

class SalleMaitrePage extends StatelessWidget {
  final String salle;
  const SalleMaitrePage({super.key, required this.salle});

  Future<void> _lancer(BuildContext context) async {
    try {
      await PartieService().demarrer(salle);
    } catch (_) {
      if(!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de démarrer la partie'))
      );
      return;
    }

    if (!context.mounted) {
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => JeuPage(code: salle))
    );
  }

  Future<void> _quitter(BuildContext context) async {
    try {
      final refSalle = FirebaseFirestore.instance
          .collection('rooms')
          .doc(salle);
      final snap = await refSalle.get();

      if (snap.data()?['etat'] == 'attente') {
        final joueurs = await refSalle.collection('joueurs').get();
        for (final j in joueurs.docs) {
          await j.reference.delete();
        }
        await refSalle.delete();
      }
    } catch (_) {}
    Navigator.of(context).pop();
  }

  Future<void> _confirmerQuitter(BuildContext context) async {
    final doubleVerif = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Fermer la salle?'),
        content: const Text(
          'Quitter entraînera la fermeture de la salle et l\'expulsion de tous les joueurs'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Rester'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Fermer la salle'),
          ),
        ],
      ),
    );
    if (doubleVerif == true && context.mounted) {
      await _quitter(context);
    }
  }

  void _copier(BuildContext context) {
    Clipboard.setData(ClipboardData(text: salle));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Code copié')));
  }

  BoxDecoration _decorationCarte() {
    return BoxDecoration(
      color: const Color(0x33000000),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _violet.withValues(alpha: 0.6)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final joueursStream = FirebaseFirestore.instance
        .collection('rooms')
        .doc(salle)
        .collection('joueurs')
        .orderBy('arriveLe')
        .snapshots();
    final monUid = FirebaseAuth.instance.currentUser!.uid;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmerQuitter(context);
        }
      },
      child: MiseEnPage(
        titre: 'Ma Salle',
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- En-tête ---
                  const Icon(Icons.groups, size: 80, color: Color(0xFFB388FF)),
                  const SizedBox(height: 8),
                  const Text(
                    'Partie créée !',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Partage le code ou le QR code pour que '
                    "d'autres joueurs puissent rejoindre ta partie.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),

                  // Code
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: _decorationCarte(),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'Code de la partie',
                                style: TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 4),
                              SelectableText(
                                salle,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  letterSpacing: 6,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filled(
                          style: IconButton.styleFrom(backgroundColor: _violet),
                          onPressed: () => _copier(context),
                          icon: const Icon(Icons.copy),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // QR code
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: QrImageView(data: salle, size: 170),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Joueurs en attente + bouton
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: joueursStream,
                    builder: (context, snapshot) {
                      final docs = snapshot.data?.docs ?? [];
                      final nombre = docs.length;
                      final pret = nombre >= _minJoueurs;

                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: _decorationCarte(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.group, color: Colors.white),
                                const SizedBox(width: 8),
                                Text(
                                  '$nombre / 4 joueurs en attente',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final d in docs)
                                  PuceJoueur(
                                    key: ValueKey(d.id),
                                    uid: d.id,
                                    hote: d.id == monUid
                                  )
                              ],
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: _violet,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              onPressed: pret ? () => _lancer(context) : null,
                              icon: const Icon(Icons.play_arrow),
                              label: Text(
                                pret
                                    ? 'Commencer la partie'
                                    : 'Minimum $_minJoueurs joueurs',
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
