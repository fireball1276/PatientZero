import 'package:flutter/material.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/widgets/cartewidget.dart';
import 'package:gamenight2238588/widgets/dialoguejeu.dart';
import 'package:shared_preferences/shared_preferences.dart';


const String _cleVu = 'tutoriel_vu';

class _Etape {
  final String titre;
  final String texte;
  final Widget illustration;
  const _Etape(this.titre, this.texte, this.illustration);
}

Widget _cartes(List<CarteModele> cartes) {
  return Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final carte in cartes)
        CarteWidget(carte: carte, largeur: 58)
    ]
  );
}

Widget _icones(List<IconData> icones) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 16,
    children: [
      for(final icone in icones)
        Icon(icone, size: 44, color: const Color(0xFFB388FF))
    ]
  );
}

final List<_Etape> _etapes = [
  _Etape(
    'But du jeu',
    'Sois le premier à avoir 4 organes de couleurs différentes sains ou immunisés',
    _cartes(const [
      CarteModele(id: 1, type: TypeCarte.organe, couleur: Couleur.rouge),
      CarteModele(id: 2, type: TypeCarte.organe, couleur: Couleur.bleu),
      CarteModele(id: 3, type: TypeCarte.organe, couleur: Couleur.jaune),
      CarteModele(id: 4, type: TypeCarte.organe, couleur: Couleur.vert),
    ])
  ),
  _Etape(
    'Pendant ton tour',
    'Joue une carte ou défausses-en une, puis tu pioches(automatiquement) pour garder 5 cartes. Avec moins de 5 cartes, tu peux aussi seulement piger.',
    _icones(const [Icons.play_arrow, Icons.delete_outline, Icons.add_card])
  ),
  _Etape(
    'Poser un organe',
    'Pose un organe sur ton plateau. Tu ne peux avoir qu\'un organe de chaque couleur.',
    _cartes(const [
      CarteModele(id: 5, type: TypeCarte.organe, couleur: Couleur.rouge)
    ])
  ),
  _Etape(
    'Virus et médicament',
    'Un virus infecte l\'organe d\'un adversaire (de la même couleur). Un deuxième virus le détruit. Un médicament soigne un organe infecté, ou immunise un organe sain : il devient intouchable.',
    _cartes(const [
      CarteModele(id: 6, type: TypeCarte.virus, couleur: Couleur.rouge),
      CarteModele(id: 7, type: TypeCarte.medicament, couleur: Couleur.rouge)
    ])
  ),
  _Etape(
    'Vol d\'organe',
    'Joue une paire de cartes avec le même symbole pour voler un organe non immunisé à un adversaire, à condition de ne pas posséder déjà sa couleur.',
    _cartes(const [
      CarteModele(id: 8, type: TypeCarte.volOrgane, symbole: SymboleVolOrgane.scalpel),
      CarteModele(id: 9, type: TypeCarte.volOrgane, symbole: SymboleVolOrgane.scalpel),
    ])
  ),
  _Etape(
    'Cartes spéciales',
    'Guérison totale : retire le virus d\'un de tes organes. '
        '\nPige aléatoire : prends une carte au hasard à un adversaire. '
        '\nÉchange de main : échange ta main avec celle d\'un adversaire. '
        '\nMutation : elle devient la carte de ton choix.',
    _cartes(const [
      CarteModele(id: 10, type: TypeCarte.guerisonTotale),
      CarteModele(id: 11, type: TypeCarte.pigeAleatoire),
      CarteModele(id: 12, type: TypeCarte.echangeMains),
      CarteModele(id: 13, type: TypeCarte.mutation),
    ]),
  ),
  _Etape(
    'Refus',
    'Quand un adversaire t\'attaque et que tu as un Refus, une fenêtre s\'ouvre : tu peux annuler son coup.',
    _cartes(const [CarteModele(id: 14, type: TypeCarte.refus)]),
  ),
  _Etape(
    'Points',
    'Chaque action rapporte des points, affichés sous chaque pseudo. '
        'À la fin, celui qui a rassembler les 4 organes sains ou immunisé de chaque couleur est en tête du classement, suivi des autres selon leurs points.',
    _icones(const [Icons.star, Icons.emoji_events]),
  ),
];

Future<void> ouvrirTutoriel(BuildContext context) async {
  await ouvrirDialogue<void>(
    context,
    builder: (_) => const _TutorielDialogue()
  );
  final sharedPreference = await SharedPreferences.getInstance();
  await sharedPreference.setBool(_cleVu, true);
}

Future<void> tutorielPremiereFois(BuildContext context) async {
  final sharedPrefs = await SharedPreferences.getInstance();
  if(sharedPrefs.getBool(_cleVu) == true || !context.mounted) {
    return;
  }
  await ouvrirTutoriel(context);
}


class _TutorielDialogue extends StatefulWidget {
  const _TutorielDialogue();

  @override
  State<_TutorielDialogue> createState() => _TutorielDialogueState();
}

class _TutorielDialogueState extends State<_TutorielDialogue> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final etape = _etapes[_i];
    final derniere = _i == _etapes.length - 1;

    return DialogueJeu(
      titre: etape.titre,
      icone: Icons.menu_book,
      actions: [
        if (_i == 0)
          BoutonDialogue(texte: 'Passer', onTap: () => Navigator.pop(context))
        else
          BoutonDialogue(
            texte: 'Précédent',
            onTap: () => setState(() => _i--),
          ),
        BoutonDialogue(
          texte: derniere ? 'Terminer' : 'Suivant',
          principal: true,
          onTap: () {
            if (derniere) {
              Navigator.pop(context);
            } else {
              setState(() => _i++);
            }
          },
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          etape.illustration,
          const SizedBox(height: 16),
          Text(etape.texte),
          const SizedBox(height: 12),
          Text(
            '${_i + 1} / ${_etapes.length}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}