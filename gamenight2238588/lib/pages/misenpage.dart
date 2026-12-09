import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/background.dart';

class MiseEnPage extends StatelessWidget {
  final String titre;
  final Widget child;
  const MiseEnPage({super.key, required this.titre, required this.child});

  @override
  Widget build(BuildContext context) {
    return Background(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(titre),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SafeArea(child: child),
      ),
    );
  }
}