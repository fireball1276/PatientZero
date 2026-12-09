import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/misenpage.dart';
import 'package:gamenight2238588/pages/sallejoueurpage.dart';
import 'package:gamenight2238588/pages/scanqrpage.dart';
import 'boutonjeu.dart';


const int _maxJoueurs = 4;

class RejoindrePage extends StatefulWidget {
  const RejoindrePage({super.key});

  @override
  State<RejoindrePage> createState() => _RejoindrePageState();
}

class _RejoindrePageState extends State<RejoindrePage> {
  final _controleur = TextEditingController();
  String? _erreur;
  bool _enCours = false;

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  Future<void> _rejoindre([String? codeScanne]) async {
    final code = (codeScanne ?? _controleur.text).trim().toUpperCase();

    if (code.isEmpty) {
      setState(() {
        _erreur = 'Entrer l\'identifiant de la salle';
      });
      return;
    }
    if (_enCours) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _enCours = true;
    });

    try {
      final salle = FirebaseFirestore.instance.collection('rooms').doc(code);
      final snap = await salle.get();

      if (!snap.exists || snap.data()?['etat'] != 'attente') {
        if (!mounted) {
          return;
        }
        setState(() {
          _erreur = "Cette salle n'existe pas";
        });
        return;
      }

      final uid = FirebaseAuth.instance.currentUser!.uid;

      final joueurs = await salle.collection('joueurs').get();
      final dejaEntree = joueurs.docs.any((d) => d.id == uid);
      if(!dejaEntree && joueurs.docs.length >= _maxJoueurs) {
        if(!mounted) {
          return;
        }
        setState(() {
          _erreur = 'La salle est pleine (4 joueurs max)';
        });
        return;
      }

      await salle.collection('joueurs').doc(uid).set({
        'uid': uid,
        'arriveLe': FieldValue.serverTimestamp(),
        'connecte': true
      });
      
      if(!mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SalleJoueurPage(code: code)),
      );
    } catch (_) {
      if(!mounted) {
        return;
      }
      setState(() {
        _erreur = 'Impossible de rejoindre la salle';
      });
    } finally {
      if(mounted) {
        setState(() {
          _enCours = false;
        });
      }
    }
  }

  Future<void> _scanner() async {
    final valeur = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanQrPage())
    );
    if(valeur != null && mounted) {
      _rejoindre(valeur);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MiseEnPage(
      titre: 'Rejoindre une partie',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final paysage = constraints.maxWidth > constraints.maxHeight;
          final saisieId = _carteSaisiId();
          final scanQR = _carteScanQR();

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: paysage
                  ? ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: saisieId),
                            const SizedBox(width: 16),
                            Expanded(child: scanQR),
                          ],
                        ),
                      ),
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          saisieId,
                          const SizedBox(height: 16),
                          scanQR,
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _carteSaisiId() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Identifiant de la salle',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Demandez au maître de la partie',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controleur,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _rejoindre(),
            onChanged: (_) {
              if (_erreur != null) setState(() => _erreur = null);
            },
            style: const TextStyle(color: Colors.white),
            cursorColor: Colors.white,
            decoration: InputDecoration(
              hintText: 'Identifiant de la salle',
              errorText: _erreur,
              errorStyle: const TextStyle(color: Color(0xFFFF8A8A)),
              prefixIcon: const Icon(
                Icons.meeting_room_outlined,
                color: Colors.white70,
              ),
              filled: true,
              fillColor: const Color(0x22FFFFFF),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Colors.white24),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFB026FF),
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFFF8A8A)),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFFF8A8A),
                  width: 2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          BoutonJeu(
            titre: 'Rejoindre',
            icone: Icons.play_arrow_outlined,
            couleurs: CouleursJeu.vert,
            onTap: _rejoindre,
          ),
        ],
      ),
    );
  }

  Widget _carteScanQR() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.qr_code_scanner, size: 48, color: Colors.white70),
          const SizedBox(height: 12),
          const Text(
            'Scanner le code QR',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pointez la caméra vers le code affiché par l\'organisateur',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          BoutonJeu(
            titre: 'Scanner',
            icone: Icons.camera_alt_outlined,
            couleurs: CouleursJeu.violet,
            onTap: _scanner,
          ),
        ],
      ),
    );
  }
}
