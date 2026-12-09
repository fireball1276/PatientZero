import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/modeles/organe_en_jeu.dart';
import 'package:gamenight2238588/pages/background.dart';
import 'package:gamenight2238588/pages/boutonjeu.dart';
import 'package:gamenight2238588/pages/pucejoueur.dart';
import 'package:gamenight2238588/providers/partieprovider.dart';
import 'package:gamenight2238588/utils/reglesjeu.dart';
import 'package:gamenight2238588/widgets/cartewidget.dart';
import 'package:gamenight2238588/widgets/dialoguejeu.dart';
import 'package:gamenight2238588/widgets/plateauwidget.dart';
import 'package:gamenight2238588/widgets/tutorielwidget.dart';
import 'package:provider/provider.dart';

const Color _violet = Color(0xFF7C4DFF);
const Color _lueur = Color(0xFFB388FF);

class JeuPage extends StatelessWidget {
  final String code;
  const JeuPage({super.key, required this.code});

  Future<void> _confirmerQuitter(BuildContext context) async {
    final partiePro = context.read<PartieProvider>();
    final finPourTous = partiePro.estMaitre && partiePro.etat == 'en_cours';

    final bool? veutQuitter = await ouvrirDialogue<bool>(
      context,
      builder: (dialogContext) => DialogueJeu(
        titre: 'Quitter la partie ?',
        icone: Icons.logout,
        actions: [
          BoutonDialogue(
            texte: 'Rester',
            onTap: () => Navigator.pop(dialogContext, false),
          ),
          BoutonDialogue(
            texte: 'Quitter',
            principal: true,
            onTap: () => Navigator.pop(dialogContext, true),
          ),
        ],
        child: Text(
          finPourTous
              ? "Tu es l'hôte : si tu quittes, la partie prendra fin pour tous les joueurs"
              : 'Tu quitteras la partie en cours',
        ),
      ),
    );
    if (veutQuitter != true || !context.mounted) {
      return;
    }
    await partiePro.quitter();
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PartieProvider(code),
      child: Builder(
        builder: (context) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _confirmerQuitter(context);
            }
          },
          child: Scaffold(
            body: Background(
              child: SafeArea(
                child: _VueJeu(onQuitter: () => _confirmerQuitter(context)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VueJeu extends StatefulWidget {
  final VoidCallback onQuitter;
  const _VueJeu({required this.onQuitter});

  @override
  State<_VueJeu> createState() => _VueJeuState();
}

class _VueJeuState extends State<_VueJeu> {
  late final PartieProvider _partie;
  bool _sorti = false;
  List<int> _choisies = [];
  bool _finAffichee = false;
  bool _actionRefusOuvert = false;

  @override
  void initState() {
    super.initState();
    _partie = context.read<PartieProvider>();
    _partie.addListener(_surChangement);
  }

  @override
  void dispose() {
    _partie.removeListener(_surChangement);
    super.dispose();
  }

  void _surChangement() {
    final refus = _partie.messageRefus;
    _verifierActionRefus();
    if (refus != null) {
      _partie.messageRefusVu();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(refus)));
    }
    if (!_finAffichee && _partie.estTerminee && _partie.gagnant != null) {
      _finAffichee = true;
      _afficherFin();
      return;
    }

    if (_sorti || _partie.estMaitre || _partie.etat != 'abandonnee') {
      return;
    }
    _sorti = true;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("L'hôte a quitté la partie")));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _verifierActionRefus() {
    final att = _partie.enAttente;

    // Plus d'attente : on ferme la fenêtre si elle est encore ouverte
    if (att == null) {
      _actionRefusOuvert = false;
      return;
    }

    if (att['cibleUid'] != _partie.monUid || _actionRefusOuvert) {
      return;
    }
    _actionRefusOuvert = true;
    _afficherActionRefus(att);
  }

  Future<void> _afficherActionRefus(Map<String, dynamic> att) async {
    final reponse = await ouvrirDialogue<bool>(
      context,
      fermable: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: _DialogueRefus(
            partie: _partie,
            auteurUid: att['auteurUid'] as String,
            carte: att['carte'] as String,
          ),
        );
      },
    );

    if (reponse == null || !mounted) {
      return;
    }
    await _envoyer(reponse ? _partie.refuser : _partie.accepter);
  }

  Future<void> _afficherFin() async {
    final moi = _partie.gagnant == _partie.monUid;
    final rang = _partie.classement;

    await ouvrirDialogue<void>(
      context,
      fermable: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: DialogueJeu(
          titre: moi ? 'Tu as gagné !' : 'Partie terminée',
          icone: Icons.emoji_events,
          actions: [
            BoutonDialogue(
              texte: "Retour à l'accueil",
              principal: true,
              onTap: () => Navigator.pop(dialogContext),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rang.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 32,
                        child: Text(
                          i == 0 ? '🏆' : '${i + 1}.',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: PuceJoueur(
                              key: ValueKey(rang[i]),
                              uid: rang[i],
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '${_partie.pointsDe(rang[i])} pts',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _toucher(List<CarteModele> main, CarteModele carte) {
    setState(() {
      // Toucher une carte déjà choisie désélectionne tout
      if (_choisies.contains(carte.id)) {
        _choisies = [];
        return;
      }

      _choisies = [carte.id];

      if (carte.type == TypeCarte.volOrgane) {
        final partenaire = main
            .where(
              (c) =>
                  c.id != carte.id &&
                  c.type == TypeCarte.volOrgane &&
                  c.symbole == carte.symbole,
            )
            .firstOrNull;

        if (partenaire != null) {
          _choisies = [carte.id, partenaire.id];
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Il te faut une paire pour jouer ce type de carte'),
            ),
          );
        }
      }
    });
  }

  // Une carte seule, ou une paire de vols avec le même symbole
  bool _selectionValide(List<CarteModele> main, List<int> ids) {
    if (ids.length == 1) {
      final c = main.firstWhere((c) => c.id == ids.first);
      return c.type != TypeCarte.volOrgane;
    }
    if (ids.length == 2) {
      final cartes = main.where((c) => ids.contains(c.id)).toList();
      return cartes.every((c) => c.type == TypeCarte.volOrgane) &&
          cartes[0].symbole == cartes[1].symbole;
    }
    return false;
  }

  Future<void> _envoyer(Future<void> Function() envoi) async {
    try {
      await envoi();
      if (mounted) {
        setState(() => _choisies = []);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Impossible d'envoyer ton coup. Réessaie."),
        ),
      );
    }
  }

  Future<void> _jouer(PartieProvider partieProvider, List<int> ids) async {
    final cartes = partieProvider.maMain
        .where((c) => ids.contains(c.id))
        .toList();

    if (cartes.length == 2) {
      await _jouerVol(partieProvider, cartes);
      return;
    }

    final carte = cartes.single;
    switch (carte.type) {
      case TypeCarte.organe:
        final dejaLa = partieProvider
            .plateauDe(partieProvider.monUid)
            .any((o) => o.couleur == carte.couleur);
        if (dejaLa) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tu as déjà cet organe')),
          );
          return;
        }
        await _envoyer(() => partieProvider.poserOrgane(carte.id));
      case TypeCarte.medicament:
        final monOrgane = partieProvider
            .plateauDe(partieProvider.monUid)
            .where((o) => o.couleur == carte.couleur)
            .firstOrNull;
        if (monOrgane == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Tu n'as pas cet organe")),
          );
          return;
        }
        if (monOrgane.etat == EtatOrgane.immunise) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cet organe est déjà immunisé')),
          );
          return;
        }
        await _envoyer(() => partieProvider.poserMedicament(carte.id));
      case TypeCarte.virus:
        await _jouerVirus(partieProvider, carte);
      case TypeCarte.guerisonTotale:
        final malades = [
          for (final o in partieProvider.plateauDe(partieProvider.monUid))
            if (o.etat == EtatOrgane.infecte) o.couleur,
        ];
        if (malades.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Aucun de tes organes n'est infecté")),
          );
          return;
        }
        final couleur = malades.length == 1
            ? malades.first
            : await _choisirOrganeMalade(malades);
        if (couleur == null || !mounted) {
          return;
        }
        await _envoyer(() => partieProvider.guerisonTotale(carte.id, couleur));
      case TypeCarte.pigeAleatoire:
        final cibles = [
          for (final uid in partieProvider.adversaires)
            if (partieProvider.nbCartesDe(uid) > 0) uid,
        ];
        if (cibles.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Aucun adversaire n'a de cartes")),
          );
          return;
        }
        final String? choix = cibles.length == 1
            ? cibles.first
            : await _choisirAdversaire(cibles);
        if (choix == null || !mounted) {
          return;
        }
        await _envoyer(() => partieProvider.pigeAleatoire(carte.id, choix));
      case TypeCarte.echangeMains:
        final cibles = partieProvider.adversaires;
        if (cibles.isEmpty) {
          return;
        }
        final String? choix = cibles.length == 1
            ? cibles.first
            : await _choisirAdversaire(cibles);
        if (choix == null || !mounted) {
          return;
        }
        await _envoyer(() => partieProvider.echangeMains(carte.id, choix));
      case TypeCarte.mutation:
        await _jouerMutation(partieProvider, carte);
      case TypeCarte.refus:
        _message('Le refus se joue en réponse à une attaque');
      default:
        _message('Carte bientot disponible');
    }
  }

  Future<Couleur?> _choisirOrganeMalade(
    List<Couleur> couleurs, {
    String titre = 'Quel organe soigner ?',
  }) {
    return ouvrirDialogue<Couleur>(
      context,
      builder: (dialogContext) => DialogueJeu(
        titre: titre,
        icone: Icons.healing,
        actions: [
          BoutonDialogue(
            texte: 'Annuler',
            onTap: () => Navigator.pop(dialogContext),
          ),
        ],
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in couleurs)
              ActionChip(
                avatar: Icon(c.iconeOrgane, size: 18, color: c.couleurTexte),
                label: Text(c.nomOrgane),
                backgroundColor: c.couleurUi,
                labelStyle: TextStyle(color: c.couleurTexte),
                onPressed: () => Navigator.pop(dialogContext, c),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _jouerVirus(PartieProvider p, CarteModele carte) async {
    final cibles = [
      for (final uid in p.adversaires)
        if (p
            .plateauDe(uid)
            .any(
              (o) =>
                  o.couleur == carte.couleur && o.etat != EtatOrgane.immunise,
            ))
          uid,
    ];

    if (cibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Aucun adversaire n'a cet organe (ou il est immunisé)"),
        ),
      );
      return;
    }

    final String? choix = cibles.length == 1
        ? cibles.first
        : await _choisirAdversaire(cibles);

    if (choix == null || !mounted) {
      return;
    }
    await _envoyer(() => p.poserVirus(carte.id, choix));
  }

  Future<void> _jouerMutation(PartieProvider p, CarteModele carte) async {
    final monPlateau = p.plateauDe(p.monUid);
    final mesCouleurs = monPlateau.map((organe) => organe.couleur).toSet();

    final peutOrgane = mesCouleurs.length < Couleur.values.length;
    final peutVirus = p.adversaires.any(
      (uid) =>
          p.plateauDe(uid).any((organe) => organe.etat != EtatOrgane.immunise),
    );
    final peutMedicament = monPlateau.any(
      (organe) => organe.etat != EtatOrgane.immunise,
    );
    final peutGuerison = monPlateau.any(
      (organe) => organe.etat == EtatOrgane.infecte,
    );
    final peutPige = p.adversaires.any((uid) => p.nbCartesDe(uid) > 0);

    final options = <TypeCarte, String>{
      if (peutOrgane) TypeCarte.organe: 'Organe',
      if (peutVirus) TypeCarte.virus: 'Virus',
      if (peutMedicament) TypeCarte.medicament: 'Médicament',
      if (peutGuerison) TypeCarte.guerisonTotale: 'Guérison totale',
      if (peutPige) TypeCarte.pigeAleatoire: 'Pige aléatoire',
    };

    if (options.isEmpty) {
      _message('Aucune transformation possible pour le moment');
      return;
    }

    final type = await ouvrirDialogue<TypeCarte>(
      context,
      builder: (dialogContext) => DialogueJeu(
        titre: 'Se transformer en...',
        icone: Icons.auto_awesome,
        actions: [
          BoutonDialogue(
            texte: 'Annuler',
            onTap: () => Navigator.pop(dialogContext),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in options.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: FilledButton.tonal(
                  onPressed: () => Navigator.pop(dialogContext, e.key),
                  child: Text(e.value),
                ),
              ),
          ],
        ),
      ),
    );
    if (type == null || !mounted) {
      return;
    }

    Couleur? couleur;
    if (type == TypeCarte.organe ||
        type == TypeCarte.virus ||
        type == TypeCarte.medicament) {
      final couleursPossibles = switch (type) {
        TypeCarte.organe => [
          for (final c in Couleur.values)
            if (!mesCouleurs.contains(c)) c,
        ],
        TypeCarte.virus => [
          for (final c in Couleur.values)
            if (p.adversaires.any(
              (uid) => p
                  .plateauDe(uid)
                  .any(
                    (organe) =>
                        organe.couleur == c &&
                        organe.etat != EtatOrgane.immunise,
                  ),
            ))
              c,
        ],
        TypeCarte.medicament => [
          for (final organe in monPlateau)
            if (organe.etat != EtatOrgane.immunise) organe.couleur,
        ],
        _ => <Couleur>[],
      };

      couleur = couleursPossibles.length == 1
          ? couleursPossibles.first
          : await _choisirOrganeMalade(
              couleursPossibles,
              titre: 'Quelle couleur ?',
            );
      if (couleur == null || !mounted) {
        return;
      }
    }

    String? cible;
    Couleur? couleurOrgane;

    if (type == TypeCarte.virus) {
      final cibles = [
        for (final uid in p.adversaires)
          if (p
              .plateauDe(uid)
              .any(
                (organe) =>
                    organe.couleur == couleur &&
                    organe.etat != EtatOrgane.immunise,
              ))
            uid,
      ];
      cible = cibles.length == 1
          ? cibles.first
          : await _choisirAdversaire(cibles);
      if (cible == null || !mounted) {
        return;
      }
    } else if (type == TypeCarte.pigeAleatoire) {
      final cibles = [
        for (final uid in p.adversaires)
          if (p.nbCartesDe(uid) > 0) uid,
      ];
      cible = cibles.length == 1
          ? cibles.first
          : await _choisirAdversaire(cibles);
      if (cible == null || !mounted) {
        return;
      }
    } else if (type == TypeCarte.guerisonTotale) {
      final malades = [
        for (final organe in monPlateau)
          if (organe.etat == EtatOrgane.infecte) organe.couleur,
      ];
      couleurOrgane = malades.length == 1
          ? malades.first
          : await _choisirOrganeMalade(malades);
      if (couleurOrgane == null || !mounted) {
        return;
      }
    }

    await _envoyer(
      () => p.muter(
        carte.id,
        type,
        couleur: couleur,
        cibleUid: cible,
        couleurOrgane: couleurOrgane,
      ),
    );
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<String?> _choisirAdversaire(List<String> uids) {
    return ouvrirDialogue<String>(
      context,
      builder: (dialogContext) => DialogueJeu(
        titre: 'Quel adversaire choisir ?',
        icone: Icons.person_search,
        actions: [
          BoutonDialogue(
            texte: 'Annuler',
            onTap: () => Navigator.pop(dialogContext),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final uid in uids)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.pop(dialogContext, uid),
                  child: PuceJoueur(key: ValueKey(uid), uid: uid),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _jouerVol(
    PartieProvider partieProvider,
    List<CarteModele> paire,
  ) async {
    // Les organes volables
    final mesCouleurs = partieProvider
        .plateauDe(partieProvider.monUid)
        .map((o) => o.couleur)
        .toSet();
    final cibles = <String, List<Couleur>>{};
    for (final uid in partieProvider.adversaires) {
      final volables = [
        for (final organe in partieProvider.plateauDe(uid))
          if (organe.etat != EtatOrgane.immunise &&
              !mesCouleurs.contains(organe.couleur))
            organe.couleur,
      ];
      if (volables.isNotEmpty) {
        cibles[uid] = volables;
      }
    }

    if (cibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun organe à voler pour le moment')),
      );
      return;
    }

    final choix = await ouvrirDialogue<(String, Couleur)>(
      context,
      builder: (dialogContext) => DialogueJeu(
        titre: 'Quel organe voler ?',
        icone: Icons.pan_tool,
        actions: [
          BoutonDialogue(
            texte: 'Annuler',
            onTap: () => Navigator.pop(dialogContext),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in cibles.entries) ...[
              PuceJoueur(key: ValueKey(e.key), uid: e.key),
              const SizedBox(height: 6),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  for (final c in e.value)
                    ActionChip(
                      avatar: Icon(
                        c.iconeOrgane,
                        size: 18,
                        color: c.couleurTexte,
                      ),
                      label: Text(c.nomOrgane),
                      backgroundColor: c.couleurUi,
                      labelStyle: TextStyle(color: c.couleurTexte),
                      onPressed: () => Navigator.pop(dialogContext, (e.key, c)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );

    if (choix == null || !mounted) {
      return;
    }
    await _envoyer(
      () => partieProvider.voler(
        carteId: paire[0].id,
        carteId2: paire[1].id,
        cibleUid: choix.$1,
        couleurOrgane: choix.$2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PartieProvider>();

    if (p.erreur != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            p.erreur!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      );
    }
    if (!p.pret) {
      return const Center(child: CircularProgressIndicator());
    }

    // Les cartes choisies qui sont encore dans ma main
    final choisies = _choisies
        .where((id) => p.maMain.any((c) => c.id == id))
        .toList();
    final monTour = p.estMonTour && !p.envoiEnCours && p.enAttente == null;
    final peutDefausser = monTour && choisies.length == 1;
    final peutJouer = monTour && _selectionValide(p.maMain, choisies);

    return LayoutBuilder(
      builder: (context, c) {
        final paysage = c.maxWidth > c.maxHeight;
        final zone = min(c.maxWidth - 24, 1000.0);
        final colonnes = max(
          1,
          min(p.adversaires.length, (zone / 200).floor()),
        );
        final largeurAdv = (zone - 8 * (colonnes - 1)) / colonnes;
        final largeurCarte = paysage
            ? 44.0
            : ((c.maxWidth - 80) / 4.2).clamp(52.0, 84.0).toDouble();

        // Les adversaires, en haut
        final adversaires = Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final uid in p.adversaires)
              SizedBox(
                width: largeurAdv,
                child: PlateauWidget(
                  key: ValueKey(uid),
                  code: p.code,
                  uid: uid,
                  anneau: couleurAnneau(p.ordre.indexOf(uid)),
                  organes: p.plateauDe(uid),
                  nbCartes: p.nbCartesDe(uid),
                  joueurTourActif: p.joueurActif == uid,
                  points: p.pointsDe(uid),
                ),
              ),
          ],
        );

        // Mon plateau
        final moi = PlateauWidget(
          key: ValueKey(p.monUid),
          code: p.code,
          uid: p.monUid,
          anneau: couleurAnneau(p.ordre.indexOf(p.monUid)),
          organes: p.plateauDe(p.monUid),
          nbCartes: p.nbCartesDe(p.monUid),
          joueurTourActif: p.estMonTour,
          grand: true,
          points: p.pointsDe(p.monUid),
        );

        final centre = _Centre(nbPioche: p.nbPioche, defausse: p.defausse);
        final Widget milieu = Column(
          children: [
            Row(
              children: [
                centre,
                const SizedBox(width: 12),
                const Expanded(child: _BoiteTour()),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: moi,
              ),
            ),
          ],
        );

        // Bas de l'écran : ma main et les boutons
        final main = _MainEventail(
          cartes: p.maMain,
          largeur: largeurCarte,
          choisies: choisies,
          onTap: (id) =>
              _toucher(p.maMain, p.maMain.firstWhere((c) => c.id == id)),
        );
        final pastille = Text(
          'Ta main : ${p.maMain.length} / 5 cartes',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        );
        final jouer = BoutonJeu(
          titre: 'Jouer',
          icone: Icons.play_arrow,
          couleurs: CouleursJeu.vert,
          onTap: peutJouer ? () => _jouer(p, choisies) : null,
          compact: paysage,
        );
        final defausser = BoutonJeu(
          titre: 'Défausser',
          icone: Icons.delete_outline,
          couleurs: CouleursJeu.gris,
          onTap: peutDefausser
              ? () => _envoyer(() => p.defausser(choisies.first))
              : null,
          compact: paysage,
        );
        final piger = BoutonJeu(
          titre: 'Piger',
          icone: Icons.add_card,
          couleurs: CouleursJeu.violet,
          onTap: monTour && p.maMain.length < 5
              ? () => _envoyer(p.piger)
              : null,
          compact: paysage,
        );
        final quitter = IconButton(
          tooltip: 'Quitter',
          onPressed: widget.onQuitter,
          icon: const Icon(Icons.logout, color: Colors.white70),
        );
        final regles = IconButton(
          tooltip: 'Règles',
          onPressed: () => ouvrirTutoriel(context),
          icon: const Icon(Icons.menu_book, color: Colors.white70),
        );

        if (paysage) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    spacing: 8,
                    children: [
                      for (final uid in p.adversaires)
                        PlateauWidget(
                          key: ValueKey(uid),
                          code: p.code,
                          uid: uid,
                          anneau: couleurAnneau(p.ordre.indexOf(uid)),
                          organes: p.plateauDe(uid),
                          nbCartes: p.nbCartesDe(uid),
                          joueurTourActif: p.joueurActif == uid,
                          points: p.pointsDe(uid),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 7,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 8, 8, 0),
                      child: Row(
                        children: [
                          centre,
                          const SizedBox(width: 8),
                          const Expanded(child: _BoiteTour()),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(width: 360, child: moi),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0x55000000),
                        border: Border(top: BorderSide(color: Colors.white24)),
                      ),
                      child: Row(
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [quitter, regles],
                          ),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [main, pastille],
                            ),
                          ),
                          SizedBox(
                            width: 150,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 4,
                              children: [jouer, defausser, piger],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        adversaires,
                        const SizedBox(height: 12),
                        milieu,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: const BoxDecoration(
                color: Color(0x55000000),
                border: Border(top: BorderSide(color: Colors.white24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  main,
                  Row(
                    children: [
                      quitter,
                      Expanded(child: Center(child: pastille)),
                      regles,
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(child: jouer),
                      Expanded(child: defausser),
                      Expanded(child: piger),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MainEventail extends StatelessWidget {
  final List<CarteModele> cartes;
  final double largeur;
  final List<int> choisies;
  final ValueChanged<int> onTap;

  const _MainEventail({
    required this.cartes,
    required this.largeur,
    required this.choisies,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hauteur = largeur * 1.4 + 34;

    if (cartes.isEmpty) {
      return SizedBox(
        height: hauteur,
        child: const Center(
          child: Text('Main vide', style: TextStyle(color: Colors.white54)),
        ),
      );
    }

    return SizedBox(
      height: hauteur,
      child: LayoutBuilder(
        builder: (context, c) {
          final totalCartes = cartes.length;
          final espacement = totalCartes == 1
              ? 0.0
              : max(
                  12.0,
                  min(
                    largeur * 0.75,
                    (c.maxWidth - largeur) / (totalCartes - 1),
                  ),
                );
          final total = largeur + espacement * (totalCartes - 1);
          final debut = max(0.0, (c.maxWidth - total) / 2);
          final milieu = (totalCartes - 1) / 2;

          final indices = [
            for (var i = 0; i < totalCartes; i++)
              if (!choisies.contains(cartes[i].id)) i,
            for (var i = 0; i < totalCartes; i++)
              if (choisies.contains(cartes[i].id)) i,
          ];

          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final i in indices)
                Positioned(
                  key: ValueKey(cartes[i].id),
                  left: debut + espacement * i,
                  top: choisies.contains(cartes[i].id)
                      ? 0
                      : 18 + (i - milieu) * (i - milieu) * 3,
                  child: GestureDetector(
                    onTap: () => onTap(cartes[i].id),
                    child: Transform.rotate(
                      angle: choisies.contains(cartes[i].id)
                          ? 0
                          : (i - milieu) * 0.08,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(largeur * 0.12),
                          boxShadow: choisies.contains(cartes[i].id)
                              ? const [
                                  BoxShadow(
                                    color: _lueur,
                                    blurRadius: 14,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: CarteWidget(carte: cartes[i], largeur: largeur),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Centre extends StatelessWidget {
  final int nbPioche;
  final List<CarteModele> defausse;

  const _Centre({required this.nbPioche, required this.defausse});

  @override
  Widget build(BuildContext context) {
    const largeur = 56.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        _PileCartes(
          titre: 'Pioche',
          valeur: '$nbPioche',
          child: const _DosCarte(largeur: largeur),
        ),
        _PileCartes(
          titre: 'Défausse',
          valeur: '${defausse.length}',
          child: defausse.isEmpty
              ? const _DefausseVide(largeur: largeur)
              : CarteWidget(carte: defausse.last, largeur: largeur),
        ),
      ],
    );
  }
}

class _PileCartes extends StatelessWidget {
  final String titre;
  final String valeur;
  final Widget child;

  const _PileCartes({
    required this.titre,
    required this.valeur,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0x66000000),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                titre,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                valeur,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DosCarte extends StatelessWidget {
  final double largeur;

  const _DosCarte({required this.largeur});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largeur,
      height: largeur * 1.4,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B21B6), _violet],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(largeur * 0.12),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(
        Icons.coronavirus,
        size: largeur * 0.55,
        color: Colors.white54,
      ),
    );
  }
}

class _DefausseVide extends StatelessWidget {
  final double largeur;

  const _DefausseVide({required this.largeur});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largeur,
      height: largeur * 1.4,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(largeur * 0.12),
        border: Border.all(color: Colors.white24, width: 2),
      ),
      child: const Text('Vide', style: TextStyle(color: Colors.white38)),
    );
  }
}

class _BoiteTour extends StatelessWidget {
  const _BoiteTour();

  @override
  Widget build(BuildContext context) {
    final partieProvider = context.watch<PartieProvider>();
    final joueurActif = partieProvider.joueurActif;
    final estMonTour = partieProvider.estMonTour;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x44000000),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: estMonTour ? _lueur : Colors.white24,
          width: 2,
        ),
        boxShadow: estMonTour
            ? [BoxShadow(color: _lueur.withValues(alpha: 0.5), blurRadius: 12)]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: estMonTour
            ? const [
                Icon(Icons.bolt, color: _lueur, size: 28),
                Text(
                  "C'est ton tour !",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ]
            : [
                const Text(
                  'Tour de :',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                if (joueurActif != null)
                  FittedBox(
                    child: PuceJoueur(
                      key: ValueKey(joueurActif),
                      uid: joueurActif,
                    ),
                  ),
              ],
      ),
    );
  }
}

class _DialogueRefus extends StatefulWidget {
  final PartieProvider partie;
  final String auteurUid;
  final String carte;
  const _DialogueRefus({
    required this.partie,
    required this.auteurUid,
    required this.carte,
  });

  @override
  State<_DialogueRefus> createState() => _DialogueRefusState();
}

class _DialogueRefusState extends State<_DialogueRefus> {
  int _reste = dureeFenetreRefus;
  Timer? _minuteur;
  bool _ferme = false;

  @override
  void initState() {
    super.initState();
    widget.partie.addListener(_surChangement);
    _minuteur = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_reste <= 1) {
        _fermer();
        return;
      }
      setState(() => _reste--);
    });
  }

  void _fermer([bool? reponse]) {
    if (_ferme) {
      return;
    }
    _ferme = true;
    _minuteur?.cancel();
    Navigator.pop(context, reponse);
  }

  void _surChangement() {
    if (widget.partie.enAttente == null) {
      _fermer();
    }
  }

  @override
  void dispose() {
    widget.partie.removeListener(_surChangement);
    _minuteur?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DialogueJeu(
      titre: 'Tu es attaqué !',
      icone: Icons.block,
      actions: [
        BoutonDialogue(texte: 'Garder', onTap: () => _fermer(false)),
        BoutonDialogue(
          texte: 'Jouer',
          principal: true,
          onTap: () => _fermer(true),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PuceJoueur(key: ValueKey(widget.auteurUid), uid: widget.auteurUid),
          const SizedBox(height: 8),
          Text('te cible avec ${widget.carte}.'),
          const SizedBox(height: 8),
          const Text('Utiliser ta carte Refus ?'),
          const SizedBox(height: 12),
          Text(
            '$_reste s',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
