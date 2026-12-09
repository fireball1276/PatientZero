import 'package:flutter/material.dart';

class CouleursJeu {
  static const List<Color> vert = [Color(0xFF3DDC5A), Color(0xFF1B9E3A)];
  static const List<Color> violet = [Color(0xFF9B4DFF), Color(0xFF5B21B6)];
  static const List<Color> gris = [Color(0xFF6A6F9A), Color(0xFF454A70)];
}

class BoutonJeu extends StatelessWidget {
  final String titre;
  final IconData icone;
  final List<Color> couleurs;
  final VoidCallback? onTap;
  final bool compact;

  const BoutonJeu({
    super.key,
    required this.titre,
    required this.icone,
    required this.couleurs,
    required this.onTap,
    this.compact = false
  });

  @override
  Widget build(BuildContext context) {
    final formeArrondie = BorderRadius.circular(16);

    return Opacity(
      opacity: onTap != null ? 1 : 0.4,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: couleurs,
          ),
          borderRadius: formeArrondie,
          border: Border.all(color: Colors.white24, width: 2),
          boxShadow: [
            BoxShadow(
              color: couleurs.last.withAlpha(120),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: formeArrondie,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: compact ? 6 : 16, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icone, color: Colors.white),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      titre,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 14 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
