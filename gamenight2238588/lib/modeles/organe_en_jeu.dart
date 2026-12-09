import 'package:gamenight2238588/modeles/cartemodele.dart';

enum EtatOrgane { sain, infecte, immunise }

class OrganeEnJeu {
  final CarteModele carte;
  final CarteModele? virus;
  final bool immunise;

  const OrganeEnJeu({required this.carte, this.virus, this.immunise = false});

  Couleur get couleur {
    return carte.couleur!;
  }

  EtatOrgane get etat {
    if (immunise) {
      return EtatOrgane.immunise;
    }
    if (virus != null) {
      return EtatOrgane.infecte;
    }

    return EtatOrgane.sain;
  }

  bool get compte {
    return etat != EtatOrgane.infecte;
  }

  Map<String, dynamic> toJson() => {
      'carte': carte.toJson(),
      'virus': virus?.toJson(),
      'immunise': immunise
  };

  factory OrganeEnJeu.fromJson(Map<String, dynamic> json) {
    final virus = json['virus'];
    return OrganeEnJeu(
      carte: CarteModele.fromJson(
        Map<String, dynamic>.from(json['carte'] as Map),
      ),
      virus: virus == null
          ? null
          : CarteModele.fromJson(Map<String, dynamic>.from(virus as Map)),
      immunise: json['immunise'] as bool? ?? false,
    );
  }
}
