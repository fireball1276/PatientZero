import 'dart:convert';

import 'package:gamenight2238588/modeles/echomessage_modele.dart';
import 'package:gamenight2238588/services/apiexception.dart';
import 'package:http/http.dart' as http;

const String _urlEcho = 'https://northamerica-northeast1-cegep-al.cloudfunctions.net/mob456-echoroom';

class EchoroomService {
  Future<String> creerSalle(String cle) async {
    final http.Response response;
    try{
      response = await http.get(Uri.parse(_urlEcho), headers: {'Authorization': 'Bearer $cle'}).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw ApiException('Impossible de rejoindre le serveur');
    }

    if(response.statusCode == 401 || response.statusCode == 403) {
      throw ApiException('Clé refusée ou expirée');
    }

    if(response.statusCode != 200) {
      throw ApiException('Erreur du serveur (${response.statusCode})');
    }

    final token = (jsonDecode(response.body) as Map<String, dynamic>) ['token'];
    if (token is! String || token.isEmpty) {
      throw ApiException('Réponse inattendue du serveur');
    }
    return token;
  }

  Stream<EchomessageModele> ecouter(String token) async*{
    final client = http.Client();
    try {
      final requete = http.Request('GET', Uri.parse('$_urlEcho/$token'));
      final response = await client.send(requete);
    
      if(response.statusCode == 404) {
        throw ApiException('Salle introuvable');
      }
      if(response.statusCode != 200) {
        throw ApiException('Erreur du serveur (${response.statusCode})');
      }

      final lignes = response.stream.transform(utf8.decoder).transform(const LineSplitter());

      await for(final ligne in lignes) {
        if(ligne.startsWith('data:')) {
          final json = jsonDecode(ligne.substring(5));
          if(json['type'] != 'connected') {
            yield EchomessageModele.fromJson(json);
          }
        }
      }
    } finally {
      client.close();
    }
  } 

  Future<void> envoyer(
    String token, {
    required String user,
    required String text,
    Map<String, dynamic>? data
  }) async {
    final response = await http.post(
      Uri.parse('$_urlEcho/$token'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user': user, 'text': text, if(data != null) 'data': data})
    ).timeout(const Duration(seconds: 15));

    if(response.statusCode == 404) {
      throw ApiException('Salle introuvable');
    }

    if(response.statusCode != 200) {
      throw ApiException('Envoi impossible (${response.statusCode})');
    }
  }
}