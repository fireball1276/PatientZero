import 'package:flutter/material.dart';

class Background extends StatelessWidget {
  final Widget child;
  const Background({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1.2,
          colors: [Color(0xFF4A1D82), Color(0xFF1E0B3A)]
        )
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(top: 40, left: -20, child: _VirusDeco(taille: 120)),
          const Positioned(top: 200, right: 40, child: _VirusDeco(taille: 70)),
          const Positioned(bottom: 60, right: -30, child: _VirusDeco(taille: 160)),
          child
        ]
      )
    );
  }
}

class _VirusDeco extends StatelessWidget {
  final double taille;
  const _VirusDeco({required this.taille});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Icon(
        Icons.coronavirus,
        size: taille,
        color: const Color(0x0FFFFFFF),
      ),
    );
  }
}