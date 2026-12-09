import 'dart:math';

String genererPseudo() {
  const prefixes = ['Petit', 'Grand', 'Brave', 'Rusé', 'Joyeux', 'Sombre', 'Mystique', 'Calme'];
  const noms = ['Poney', 'Renard', 'Hibou', 'Loup', 'Panda', 'Corbeau', 'Chien', 'Chat'];
  final rdm = Random();
  final nombre = 1000 + rdm.nextInt(9000);
  return '${prefixes[rdm.nextInt(prefixes.length)]}${noms[rdm.nextInt(noms.length)]}$nombre';
}