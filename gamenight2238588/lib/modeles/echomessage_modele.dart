class EchomessageModele {
  final bool estConnecte;
  final String user;
  final String text;
  final DateTime? timestamp;
  final Map<String, dynamic>? data;

  EchomessageModele({
    required this.estConnecte,
    required this.user,
    required this.text,
    this.timestamp,
    this.data,
  });

  factory EchomessageModele.fromJson(Map<String, dynamic> json) {
    return EchomessageModele(
      estConnecte: json['type'] == 'connected',
      user: json['user'] as String? ?? '',
      text: json['text'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? ''),
      data: json['data'] as Map<String, dynamic>?,
    );
  }
}