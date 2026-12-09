import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/jeupage.dart';
import 'package:gamenight2238588/pages/misenpage.dart';
import 'package:gamenight2238588/pages/pucejoueur.dart';


const Color _violet = Color(0xFF7C4DFF);

class SalleJoueurPage extends StatefulWidget {
  final String code;
  const SalleJoueurPage({super.key, required this.code});

  @override
  State<SalleJoueurPage> createState() => _SalleJoueurPageState();
}

class _SalleJoueurPageState extends State<SalleJoueurPage> {
  late final _salle = FirebaseFirestore.instance
      .collection('rooms')
      .doc(widget.code);
  late final StreamSubscription _abonnement;
  late final _joueursStream = _salle.collection('joueurs').orderBy('arriveLe').snapshots();
  bool _partieLancee = false;
  String? _masterUid;

  @override
  void initState() {
    super.initState();
    _abonnement = _salle.snapshots().listen((snap) {
      if (!snap.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("L'hôte a fermé la salle")),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      } 

      final data = snap.data()!;
      final master = data['masterUid'] as String?;
      if(master != _masterUid) {
        setState(() {
          _masterUid = master;
        });
      }

      
      if (!_partieLancee && snap.data()?['etat'] == 'en_cours') {
        _partieLancee = true;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => JeuPage(code: widget.code)),
        );
      }
    });
  }

  @override
  void dispose() {
    _abonnement.cancel();
    if (!_partieLancee) {
      _salle
          .collection('joueurs')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .delete();
    }
    super.dispose();
  }

@override
  Widget build(BuildContext context) {
    return MiseEnPage(
      titre: "Salle ${widget.code}",
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.hourglass_top,
                  size: 64,
                  color: Color(0xFFB388FF),
                ),
                const SizedBox(height: 12),
                const Text(
                  'En attente que la partie débute',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _joueursStream,
                  builder: (context, snapshot) {
                    final docs = snapshot.data?.docs ?? [];
                    final nombre = docs.length;

                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0x33000000),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _violet.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.group, color: Colors.white),
                              const SizedBox(width: 8),
                              Text(
                                '$nombre / 4 joueurs',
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
                                PuceJoueur(key: ValueKey(d.id), uid: d.id, hote: d.id == _masterUid)
                            ],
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
    );
  }
}
