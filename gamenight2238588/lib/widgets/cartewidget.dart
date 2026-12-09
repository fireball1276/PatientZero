import 'package:flutter/material.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';

class CarteWidget extends StatelessWidget {
  final CarteModele carte;
  final double largeur;
  const CarteWidget({super.key, required this.carte, this.largeur = 90});

  Color get _couleur {
    switch (carte.couleur) {
      case Couleur.rouge:
        return const Color(0xFFE53935);
      case Couleur.bleu:
        return const Color(0xFF1E88E5);
      case Couleur.jaune:
        return const Color(0xFFFDD835);
      case Couleur.vert:
        return const Color(0xFF43A047);
      case null:
        return const Color(0xFF7C4DFF);
    }
  }

  IconData get _icone => switch (carte.type) {
    TypeCarte.organe => switch (carte.couleur) {
      Couleur.rouge => Icons.favorite,
      Couleur.bleu => Icons.psychology,
      Couleur.jaune => Icons.restaurant,
      Couleur.vert => Icons.air,
      null => Icons.help_outline,
    },
    TypeCarte.virus => Icons.coronavirus,
    TypeCarte.medicament => Icons.medication,
    TypeCarte.volOrgane => carte.symbole?.icone ?? Icons.pan_tool,
    TypeCarte.guerisonTotale => Icons.health_and_safety,
    TypeCarte.echangeMains => Icons.swap_horiz,
    TypeCarte.mutation => Icons.auto_awesome,
    TypeCarte.refus => Icons.block,
    TypeCarte.pigeAleatoire => Icons.shuffle,
  };

  String get _titre {
    switch(carte.type) {
      case TypeCarte.organe:
        return carte.couleur?.nomOrgane ?? 'Organe';
      case TypeCarte.virus:
        return 'Virus';
      case TypeCarte.medicament:
        return 'Médicament';
      case TypeCarte.volOrgane:
        return "Vol d'organe";
      case TypeCarte.guerisonTotale:
        return 'Guérison totale';
      case TypeCarte.echangeMains:
        return 'Échange de mains';
      case TypeCarte.mutation:
        return 'Mutation';
      case TypeCarte.refus:
        return 'Refus';
      case TypeCarte.pigeAleatoire:
        return 'Pige aléatoire';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fond = _couleur;
    final texte = ThemeData.estimateBrightnessForColor(fond) == Brightness.light ? Colors.black87 : Colors.white;
    final mutation = carte.type == TypeCarte.mutation;

   return Container(
      width: largeur,
      height: largeur * 1.4,
      padding: EdgeInsets.all(largeur * 0.08),
      decoration: BoxDecoration(
        color: mutation ? null : fond,
        gradient: mutation
            ? const SweepGradient(
                colors: [
                  Color(0xFFE53935),
                  Color(0xFFFDD835),
                  Color(0xFF43A047),
                  Color(0xFF1E88E5),
                  Color(0xFF7C4DFF),
                  Color(0xFFE53935),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(largeur * 0.12),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _icone,
            size: largeur * 0.5,
            color: mutation ? Colors.white : texte,
          ),
          SizedBox(height: largeur * 0.08),
          Text(
            _titre,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: mutation ? Colors.white : texte,
              fontSize: largeur * 0.14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
