import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gamenight2238588/modeles/cartemodele.dart';
import 'package:gamenight2238588/modeles/organe_en_jeu.dart';

Color couleurAnneau(int index) {
  const palette = [
    Color(0xFFE53935),
    Color(0xFF29B6F6),
    Color(0xFF43A047),
    Color(0xFFFFB300),
  ];
  return palette[index < 0 ? 0 : index % palette.length];
}

class PlateauWidget extends StatefulWidget {
  final String code;
  final String uid;
  final Color anneau;
  final List<OrganeEnJeu> organes;
  final int nbCartes;
  final bool joueurTourActif;
  final int points;
  final bool grand;

  const PlateauWidget({
    super.key,
    required this.code,
    required this.uid,
    required this.anneau,
    required this.organes,
    required this.nbCartes,
    required this.joueurTourActif,
    required this.points,
    this.grand = false,
  });

  @override
  State<PlateauWidget> createState() => _PlateauWidgetState();
}

class _PlateauWidgetState extends State<PlateauWidget> {
  late final Future<DocumentSnapshot<Map<String, dynamic>>> _profil =
      FirebaseFirestore.instance.collection('users').doc(widget.uid).get();
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _roster =
      FirebaseFirestore.instance
          .collection('rooms')
          .doc(widget.code)
          .collection('joueurs')
          .doc(widget.uid)
          .snapshots();

  Widget _entete() {
    final rayon = widget.grand ? 22.0 : 18.0;

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: _profil,
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final pseudo = data?['pseudo'] as String? ?? '...';
        final url = data?['photoUrl'] as String?;
        final ImageProvider? image = (url != null && url.startsWith('http'))
            ? NetworkImage(url)
            : null;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: widget.anneau, width: 3),
                  ),
                  child: CircleAvatar(
                    radius: rayon,
                    backgroundImage: image,
                    child: image == null
                        ? Text(pseudo.isEmpty ? '?' : pseudo[0].toUpperCase())
                        : null,
                  ),
                ),
                // Point vert
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: _roster,
                    builder: (context, s) {
                      final connecte = s.data?.data()?['connecte'] == true;
                      return Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: connecte
                              ? const Color(0xFF00E676)
                              : Colors.grey,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pseudo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.style, size: 13, color: Colors.white70),
                      const SizedBox(width: 3),
                      Text(
                        '${widget.nbCartes} / 5 cartes',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star, size: 13, color: Color(0xFFFFD54F)),
                      const SizedBox(width: 3),
                      Text(
                        '${widget.points} pts',
                        style: const TextStyle(
                          color: Color(0xFFFFD54F),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0x44000000),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.joueurTourActif ? widget.anneau : Colors.white24,
          width: widget.joueurTourActif ? 2 : 1,
        ),
        boxShadow: widget.joueurTourActif
            ? [
                BoxShadow(
                  color: widget.anneau.withValues(alpha: 0.5),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final plafond = widget.grand ? 56.0 : 42.0;
          final taille = ((c.maxWidth - 12) / 4)
              .clamp(26.0, plafond)
              .toDouble();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _entete(),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  for (final couleur in Couleur.values)
                    _Emplacement(
                      couleur: couleur,
                      organe: widget.organes
                          .where((o) => o.couleur == couleur)
                          .firstOrNull,
                      taille: taille,
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Emplacement extends StatelessWidget {
  final Couleur couleur;
  final OrganeEnJeu? organe;
  final double taille;

  const _Emplacement({
    required this.couleur,
    required this.organe,
    required this.taille,
  });

  @override
  Widget build(BuildContext context) {
    final refOrgane = organe;
    final rayon = BorderRadius.circular(8);

    // Emplacement vide : silhouette grise de l'organe attendu
    if (refOrgane == null) {
      return Container(
        width: taille,
        height: taille * 1.1,
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: rayon,
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(
          couleur.iconeOrgane,
          size: taille * 0.55,
          color: Colors.white30,
        ),
      );
    }

    final infecte = refOrgane.etat == EtatOrgane.infecte;
    final immunise = refOrgane.etat == EtatOrgane.immunise;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Opacity(
          opacity: infecte ? 0.6 : 1,
          child: Container(
            width: taille,
            height: taille * 1.1,
            decoration: BoxDecoration(
              color: couleur.couleurUi,
              borderRadius: rayon,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(
              couleur.iconeOrgane,
              size: taille * 0.55,
              color: couleur.couleurTexte,
            ),
          ),
        ),
        // Badge : virus (infecté) ou bouclier (immunisé)
        if (infecte || immunise)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: infecte ? Colors.red.shade700 : Colors.blue.shade700,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Icon(
                infecte ? Icons.coronavirus : Icons.shield,
                size: taille * 0.3,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}
