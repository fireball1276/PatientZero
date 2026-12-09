import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

enum EtatProfil {
  chargement,
  erreur,
  pret
}

class ProfileProvider extends ChangeNotifier {
  EtatProfil _etat = EtatProfil.chargement;
  String? _pseudo;
  String? _photoUrl;

  EtatProfil get etat {return _etat;}
  String? get pseudo {return _pseudo;}
  String? get photoUrl {return _photoUrl;}
  String get _uid {return FirebaseAuth.instance.currentUser!.uid;}
  bool get estComplet {return (_pseudo?.isNotEmpty ?? false) && (_photoUrl?.isNotEmpty ?? false);} 
  DocumentReference<Map<String, dynamic>> get _doc {
    return FirebaseFirestore.instance.collection('users').doc(_uid);
  }

  Future<void> charger() async {
    try {
      final snap = await _doc.get();
      final data = snap.data();
      _pseudo = data?['pseudo'] as String?;
      _photoUrl = data?['photoUrl'] as String?;
      _etat = EtatProfil.pret;
    } catch (e) {
      _etat = EtatProfil.erreur;
    }
    notifyListeners();
  }

  Future<void> reessayer() async {
    _etat = EtatProfil.chargement;
    notifyListeners();
    await charger();
  }

  Future<void> enregistrer({required String pseudo, XFile? photoProfile}) async {
    String? url = _photoUrl;

    if(photoProfile != null) {
      final ref = FirebaseStorage.instance.ref('profils/$_uid/photo.jpg');
      await ref.putFile(File(photoProfile.path), SettableMetadata(contentType: 'image/jpeg'));
      final base = await ref.getDownloadURL();
      url = '$base&v=${DateTime.now().millisecondsSinceEpoch}';
    }

    await _doc.set({
      'pseudo' : pseudo,
      'photoUrl' : url,
      'misAJour' : FieldValue.serverTimestamp()
    }, SetOptions(merge: true));

    _pseudo = pseudo;
    _photoUrl = url;
    notifyListeners();
  }
}