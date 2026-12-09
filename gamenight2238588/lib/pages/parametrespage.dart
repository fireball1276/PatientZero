import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/misenpage.dart';
import 'package:provider/provider.dart';

import '../providers/cleapiprovider.dart';
import 'boutonjeu.dart';

class ParametresPage extends StatefulWidget {
  const ParametresPage({super.key});

  @override
  State<ParametresPage> createState() => _ParametresPageState();
}

class _ParametresPageState extends State<ParametresPage> {
  final _controleur = TextEditingController();
  bool _masque = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _controleur.text = context.read<CleApiProvider>().cle ?? '';
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final cle = _controleur.text.trim();

    if (cle.isEmpty) {
      setState(() => _erreur = 'Entrer la clé d\'API.');
      return;
    }
    if (cle.split('.').length != 3) {
      setState(() => _erreur = 'Mauvais format de la clé');
      return;
    }

    FocusScope.of(context).unfocus();
    await context.read<CleApiProvider>().enregistrer(cle);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Clé enregistrée')));
  }

  Future<void> _effacer() async {
    await context.read<CleApiProvider>().effacer();
    if (!mounted) return;
    setState(() {
      _controleur.clear();
      _erreur = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Clé effacée')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final configuree = context.watch<CleApiProvider>().estConfiguree;

    return MiseEnPage(
      titre: 'Paramètres',
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0x33000000),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Clé d\'API',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Réservée à l\'organisateur d\'une partie. '
                    'Elle reste sur cet appareil.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        configuree ? Icons.check_circle : Icons.info_outline,
                        size: 18,
                        color: configuree
                            ? const Color(0xFF3DDC5A)
                            : Colors.white70,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        configuree ? 'Clé configurée' : 'Aucune clé configurée',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controleur,
                    obscureText: _masque,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _enregistrer(),
                    onChanged: (_) {
                      if (_erreur != null) setState(() => _erreur = null);
                    },
                    style: const TextStyle(color: Colors.white),
                    cursorColor: Colors.white,
                    decoration: InputDecoration(
                      hintText: 'Mettre la clé ici',
                      hintStyle: const TextStyle(color: Colors.white54),
                      errorText: _erreur,
                      errorStyle: const TextStyle(color: Color(0xFFFF8A8A)),
                      prefixIcon: const Icon(
                        Icons.vpn_key_outlined,
                        color: Colors.white70,
                      ),
                      suffixIcon: IconButton(
                        tooltip: _masque ? 'Afficher' : 'Masquer',
                        icon: Icon(
                          _masque ? Icons.visibility : Icons.visibility_off,
                          color: Colors.white70,
                        ),
                        onPressed: () => setState(() => _masque = !_masque),
                      ),
                      filled: true,
                      fillColor: const Color(0x22FFFFFF),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFB026FF),
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFFF8A8A)),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFFF8A8A),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  BoutonJeu(
                    titre: 'Enregistrer',
                    icone: Icons.save_outlined,
                    couleurs: CouleursJeu.vert,
                    onTap: _enregistrer,
                  ),
                  if (configuree) ...[
                    const SizedBox(height: 12),
                    BoutonJeu(
                      titre: 'Effacer la clé',
                      icone: Icons.delete_outline,
                      couleurs: CouleursJeu.gris,
                      onTap: _effacer,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
