import 'package:flutter/material.dart';

const Color _violetDialogue = Color(0xFF7C4DFF);

class DialogueJeu extends StatelessWidget {
  final String titre;
  final IconData? icone;
  final Widget child;
  final List<Widget> actions;

  const DialogueJeu({
    super.key,
    required this.titre,
    required this.child,
    this.icone,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2A1B4D), Color(0xFF150D2B)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _violetDialogue.withValues(alpha: 0.7),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _violetDialogue.withValues(alpha: 0.4),
                blurRadius: 24,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (icone != null) ...[
                Icon(icone, size: 40, color: const Color(0xFFB388FF)),
                const SizedBox(height: 8),
              ],
              Text(
                titre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: DefaultTextStyle(
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                    textAlign: TextAlign.center,
                    child: child,
                  ),
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  spacing: 8,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class BoutonDialogue extends StatelessWidget {
  final String texte;
  final VoidCallback onTap;
  final bool principal;

  const BoutonDialogue({
    super.key,
    required this.texte,
    required this.onTap,
    this.principal = false,
  });

  @override
  Widget build(BuildContext context) {
    if (principal) {
      return FilledButton(
        style: FilledButton.styleFrom(backgroundColor: _violetDialogue),
        onPressed: onTap,
        child: Text(texte),
      );
    }
    return TextButton(
      onPressed: onTap,
      child: Text(texte, style: const TextStyle(color: Colors.white70)),
    );
  }
}

Future<T?> ouvrirDialogue<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool fermable = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: fermable,
    barrierColor: Colors.black54,
    builder: builder,
  );
}
