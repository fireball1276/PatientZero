import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class CleApiProvider extends ChangeNotifier {
  static const _nomCle = 'cle_api';
  String? _cle;
  
  String? get cle {
    return _cle;
  }
  bool get estConfiguree {
    return _cle != null && _cle!.isNotEmpty;
  }

  Future<void> charger() async {
    final prefs = await SharedPreferences.getInstance();
    _cle = prefs.getString(_nomCle);
    notifyListeners();
  }

  Future<void> enregistrer(String cle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nomCle, cle);
    _cle = cle;
    notifyListeners();
  }

  Future<void> effacer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_nomCle);
    _cle = null;
    notifyListeners();
  }
}