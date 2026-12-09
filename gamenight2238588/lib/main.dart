import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gamenight2238588/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/background.dart';
import 'package:gamenight2238588/pages/boutonjeu.dart';
import 'package:gamenight2238588/pages/homepage.dart';
import 'package:gamenight2238588/pages/profilepage.dart';
import 'package:gamenight2238588/providers/cleapiprovider.dart';
import 'package:gamenight2238588/providers/profileprovider.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CleApiProvider()..charger()),
        ChangeNotifierProvider(create: (_) => ProfileProvider())
      ],
      child: const MainApp()
    )
  );
}

Future<void> _initialiser() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late Future<void> _initialisation;

  @override
  void initState() {
    super.initState();
    _initialisation = _initialiser();
  }

  void _reessayer() {
    setState(() => _initialisation = _initialiser());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PatientZero',
      debugShowCheckedModeBanner: false,
      home: FutureBuilder(
        future: _initialisation,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _EcranChargement();
          }

          if(snapshot.hasError) {
            return _EcranErreur(onReessayer: _reessayer);
          }
          return _VerificationProfile();
        }
      )
    );
  }
}

class _EcranChargement extends StatelessWidget {
  const _EcranChargement();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Background(
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _EcranErreur extends StatelessWidget {
  final VoidCallback onReessayer;
  const _EcranErreur({required this.onReessayer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.wifi_off, size: 48, color: Colors.white70),
                  const SizedBox(height: 16),
                  const Text(
                    'Connexion impossible',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold
                    )
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Vérifie ta connexion internet, puis réessaie.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  BoutonJeu(
                    titre: 'Réessayer',
                    icone: Icons.refresh,
                    couleurs: CouleursJeu.vert,
                    onTap: onReessayer,
                  ),
                ],
              )
            )
          )
        )
      )
    );
  }
}

class _VerificationProfile extends StatefulWidget {
  const _VerificationProfile();

  @override
  State<_VerificationProfile> createState() => _VerificationProfileState();
}

class _VerificationProfileState extends State<_VerificationProfile> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileProvider>().charger();
  }

  @override
  Widget build(BuildContext context) {
    final profil = context.watch<ProfileProvider>();

    switch (profil.etat) {
      case EtatProfil.chargement:
        return const _EcranChargement();
      case EtatProfil.erreur:
        return _EcranErreur(onReessayer: profil.reessayer);
      case EtatProfil.pret:
        return profil.estComplet ? const HomePage() : const ProfilePage();
    }
  }
}