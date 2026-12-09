import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/historiquepage.dart';
import 'package:gamenight2238588/pages/profilepage.dart';
import 'package:gamenight2238588/pages/sallemaitrepage.dart';
import 'package:gamenight2238588/services/apiexception.dart';
import 'package:gamenight2238588/services/echoroom_service.dart';
import 'package:gamenight2238588/utils/codesalle.dart';
import 'package:gamenight2238588/widgets/tutorielwidget.dart';
import 'background.dart';
import 'boutonjeu.dart';
import 'rejoindrepage.dart';
import '/providers/cleapiprovider.dart';
import 'parametrespage.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _creerSalle(BuildContext context) async {
    final cle = context.read<CleApiProvider>().cle!;
    try {
      final echoId = await EchoroomService().creerSalle(cle);
      final genCode = genererCodeSalle();

      final db = FirebaseFirestore.instance;
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final salleRef = db.collection('rooms').doc(genCode);

      // La salle et l'entrée du maître dans le roster
      final lot = db.batch();
      lot.set(salleRef, {
        'echoId': echoId,
        'etat': 'attente',
        'masterUid': uid,
        'jeu': 'PatientZero',
        'creeLe': FieldValue.serverTimestamp(),
      });
      lot.set(salleRef.collection('joueurs').doc(uid), {
        'uid': uid,
        'arriveLe': FieldValue.serverTimestamp(),
        'connecte': true,
      });
      await lot.commit();

      if (!context.mounted) {
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SalleMaitrePage(salle: genCode)),
      );
    } on ApiException catch (e) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de créer la salle')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cleConfiguree = context.watch<CleApiProvider>().estConfiguree;
    return _DemarrageTutoriel(
      child: Scaffold(
        body: Background(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final paysage = constraints.maxWidth > constraints.maxHeight;

                const entete = _Entete();
                final menu = _Menu(
                  cleApiConfiguree: cleConfiguree,
                  onCreer: () => _creerSalle(context),
                  onRejoindre: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RejoindrePage()),
                  ),
                  onParties: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HistoriquePage()),
                  ),
                  onProfil: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfilePage(modification: true),
                    ),
                  ),
                  onParametres: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ParametresPage()),
                  ),
                  onRegles: () => ouvrirTutoriel(context),
                );
                if (paysage) {
                  return Row(
                    children: [
                      const Expanded(child: Center(child: entete)),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: menu,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [entete, const SizedBox(height: 32), menu],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Entete extends StatelessWidget {
  const _Entete();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'PatientZero',
          style: TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
            letterSpacing: 2,
            color: Color(0xFFF2B6FF),
            shadows: [
              Shadow(color: Color(0xFFB026FF), blurRadius: 24),
              Shadow(
                color: Color(0xFF5B21B6),
                blurRadius: 4,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
        const Text(
          'Construis ton organisme.\nSabote celui des autres.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.white70),
        ),
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  final bool cleApiConfiguree;
  final VoidCallback onCreer;
  final VoidCallback onRejoindre;
  final VoidCallback onParties;
  final VoidCallback onProfil;
  final VoidCallback onParametres;
  final VoidCallback onRegles;

  const _Menu({
    required this.cleApiConfiguree,
    required this.onCreer,
    required this.onRejoindre,
    required this.onParties,
    required this.onProfil,
    required this.onParametres,
    required this.onRegles
  });

  // Affichage des boutons
  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoutonJeu(
            titre: 'Rejoindre une partie',
            icone: Icons.play_arrow_outlined,
            couleurs: CouleursJeu.vert,
            onTap: onRejoindre,
          ),
          const SizedBox(height: 12),
          BoutonJeu(
            titre: 'Créer une partie',
            icone: Icons.add_circle_outline,
            couleurs: CouleursJeu.violet,
            onTap: cleApiConfiguree ? onCreer : null,
          ),
          const SizedBox(height: 12),
          BoutonJeu(
            titre: 'Historique',
            icone: Icons.history,
            couleurs: CouleursJeu.gris,
            onTap: onParties,
          ),
          const SizedBox(height: 12),
          BoutonJeu(
            titre: 'Règles',
            icone: Icons.menu_book_outlined,
            couleurs: CouleursJeu.gris,
            onTap: onRegles
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: BoutonJeu(
                  titre: 'Profil',
                  icone: Icons.person_outline,
                  couleurs: CouleursJeu.gris,
                  onTap: onProfil,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BoutonJeu(
                  titre: 'Paramètres',
                  icone: Icons.settings_outlined,
                  couleurs: CouleursJeu.gris,
                  onTap: onParametres,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DemarrageTutoriel extends StatefulWidget {
  final Widget child;
  const _DemarrageTutoriel({required this.child});

  @override
  State<_DemarrageTutoriel> createState() => _DemarrageTutorielState();
}

class _DemarrageTutorielState extends State<_DemarrageTutoriel> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        tutorielPremiereFois(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
