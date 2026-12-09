import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PuceJoueur extends StatefulWidget {
  final String uid;
  final bool hote;
  const PuceJoueur({super.key, required this.uid, this.hote = false});

  @override
  State<PuceJoueur> createState() => _PuceJoueurState();
}

class _PuceJoueurState extends State<PuceJoueur> {
  late final Future<DocumentSnapshot<Map<String, dynamic>>> _profil =
      FirebaseFirestore.instance.collection('users').doc(widget.uid).get();

@override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: _profil,
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final pseudo = data?['pseudo'] as String? ?? 'Joueur';
        final photoUrl = data?['photoUrl'] as String?;
        final aAvatar = photoUrl != null && photoUrl.startsWith('http');
        final estMoi = widget.uid == FirebaseAuth.instance.currentUser?.uid;

        String label = pseudo;
        if (widget.hote) {
          label = '$pseudo (hôte)';
        } else if (estMoi) {
          label = '$pseudo (moi)';
        }

        return Chip(
          avatar: CircleAvatar(
            backgroundImage: aAvatar ? NetworkImage(photoUrl) : null,
            child: aAvatar
                ? null
                : Text(pseudo.isEmpty ? '?' : pseudo[0].toUpperCase()),
          ),
          label: Text(label),
        );
      },
    );
  }
}
