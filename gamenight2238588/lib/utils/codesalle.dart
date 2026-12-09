import 'dart:math';

const _caracteres = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String genererCodeSalle() {
  final rand = Random.secure();
  return List.generate(6, (_) => _caracteres[rand.nextInt(_caracteres.length)]).join();
}