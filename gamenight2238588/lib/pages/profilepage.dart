import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/background.dart';
import 'package:gamenight2238588/pages/boutonjeu.dart';
import 'package:gamenight2238588/pages/misenpage.dart';
import 'package:gamenight2238588/providers/profileprovider.dart';
import 'package:gamenight2238588/utils/pseudoaleatoire.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  final bool modification;
  const ProfilePage({super.key, this.modification = false});

  @override
  State<ProfilePage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilePage> {
  final _controleur = TextEditingController();
  final ImagePicker _selecteur = ImagePicker();
  XFile? _nouvellePhoto;
  String? _erreurPseudo;
  String? _erreurPhoto;
  bool _enCours = false;

  @override
  void initState() {
    super.initState();
    _controleur.text =
        context.read<ProfileProvider>().pseudo ?? genererPseudo();
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  Future<void> _choisirPhoto(ImageSource source) async {
    try {
      final fichier = await _selecteur.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (fichier == null) {
        return;
      }
      setState(() {
        _nouvellePhoto = fichier;
        _erreurPhoto = null;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d\'ouvrir la caméra ou la galerie.'),
        ),
      );
    }
  }

  void _ouvrirChoixPhoto() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(context);
                _choisirPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choisir dans la galerie'),
              onTap: () {
                Navigator.pop(context);
                _choisirPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _enregistrer() async {
    final pseudo = _controleur.text.trim();
    final provider = context.read<ProfileProvider>();

    setState(() {
      _erreurPseudo = (pseudo.length < 3 || pseudo.length > 20)
          ? 'Le pseudo doit avoir entre 3 et 20 caractères.'
          : null;
      _erreurPhoto = (_nouvellePhoto == null && provider.photoUrl == null)
          ? 'Choisis une photo de profil.'
          : null;
    });
    if (_erreurPseudo != null || _erreurPhoto != null) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _enCours = true);

    try {
      await provider
          .enregistrer(pseudo: pseudo, photoProfile: _nouvellePhoto)
          .timeout(const Duration(seconds: 15));
      if (!mounted) {
        return;
      }
      setState(() => _enCours = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profil enregistré')));
      if (widget.modification) {
        Navigator.pop(context);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _enCours = false;
        _erreurPhoto =
            'Enregistrement impossible. Vérifier la connexion et réessayer.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = context.watch<ProfileProvider>().photoUrl;

    ImageProvider? image;
    if (_nouvellePhoto != null) {
      image = FileImage(File(_nouvellePhoto!.path));
    } else if (photoUrl != null) {
      image = NetworkImage(photoUrl);
    }

    final contenu = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0x33000000),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.modification
                      ? 'Modifier mon profil'
                      : 'Créer votre profil',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: _enCours ? null : _ouvrirChoixPhoto,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 64,
                          backgroundColor: const Color(0x33FFFFFF),
                          backgroundImage: image,
                          child: image == null
                              ? const Icon(
                                  Icons.person,
                                  size: 64,
                                  color: Colors.white70,
                                )
                              : null,
                        ),
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Color(0xFFB026FF),
                            child: Icon(
                              Icons.camera_alt,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_erreurPhoto != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _erreurPhoto!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFFF8A8A)),
                  ),
                ],
                const SizedBox(height: 20),
                TextField(
                  controller: _controleur,
                  enabled: !_enCours,
                  maxLength: 20,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_erreurPseudo != null) {
                      setState(() => _erreurPseudo = null);
                    }
                  },
                  style: const TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Pseudo',
                    labelStyle: const TextStyle(color: Colors.white70),
                    counterStyle: const TextStyle(color: Colors.white54),
                    errorText: _erreurPseudo,
                    errorStyle: const TextStyle(color: Color(0xFFFF8A8A)),
                    suffixIcon: IconButton(
                      tooltip: 'Nouveau pseudo aléatoire',
                      icon: const Icon(Icons.casino, color: Colors.white70),
                      onPressed: _enCours
                          ? null
                          : () => setState(() {
                              _controleur.text = genererPseudo();
                              _erreurPseudo = null;
                            }),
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
                const SizedBox(height: 8),
                if (_enCours)
                  const Center(child: CircularProgressIndicator())
                else
                  BoutonJeu(
                    titre: 'Enregistrer',
                    icone: Icons.check,
                    couleurs: CouleursJeu.vert,
                    onTap: _enregistrer,
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.modification) {
      return MiseEnPage(titre: 'Mon profil', child: contenu);
    }
    return Scaffold(body: Background(child: contenu));
  }
}
