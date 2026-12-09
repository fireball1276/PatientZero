import 'package:flutter/material.dart';

enum TypeCarte {
  organe,
  virus,
  medicament,
  volOrgane,
  guerisonTotale,
  echangeMains,
  mutation,
  refus,
  pigeAleatoire,
}

enum SymboleVolOrgane {
  scalpel,
  seringue,
  bistouri,
  pince
}

extension SymboleIcone on SymboleVolOrgane {
    IconData get icone => switch (this) {
        SymboleVolOrgane.scalpel => Icons.content_cut,
        SymboleVolOrgane.seringue => Icons.vaccines,
        SymboleVolOrgane.bistouri => Icons.hardware,
        SymboleVolOrgane.pince => Icons.pan_tool,
      };
}

enum Couleur { rouge, bleu, jaune, vert }

extension CouleurOrgane on Couleur {
  String get nomOrgane {
    switch (this) {
      case Couleur.rouge:
        return 'Coeur';
      case Couleur.bleu:
        return 'Cerveau';
      case Couleur.jaune:
        return 'Estomac';
      case Couleur.vert:
        return 'Poumons';
    }
  }
}

extension StyleCouleur on Couleur {
  Color get couleurUi => switch (this) {
    Couleur.rouge => const Color(0xFFE53935),
    Couleur.bleu => const Color(0xFF1E88E5),
    Couleur.jaune => const Color(0xFFFDD835),
    Couleur.vert => const Color(0xFF43A047),
  };

  Color get couleurTexte {
    return this == Couleur.jaune ? Colors.black87 : Colors.white;
  }

  IconData get iconeOrgane => switch (this) {
    Couleur.rouge => Icons.favorite,
    Couleur.bleu => Icons.psychology,
    Couleur.jaune => Icons.restaurant,
    Couleur.vert => Icons.air,
  };
}

class CarteModele {
  final int id;
  final TypeCarte type;
  final Couleur? couleur;
  final SymboleVolOrgane? symbole;

  const CarteModele({required this.id, required this.type, this.couleur, this.symbole});

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'couleur': couleur?.name,
    'symbole': symbole?.name
  };

  factory CarteModele.fromJson(Map<String, dynamic> json) {
    final couleur = json['couleur'] as String?;
    final symbole = json['symbole'] as String?;
    return CarteModele(
      id: json['id'] as int,
      type: TypeCarte.values.byName(json['type'] as String),
      couleur: couleur == null ? null : Couleur.values.byName(couleur),
      symbole: symbole == null ? null : SymboleVolOrgane.values.byName(symbole),
    );
  }
}
