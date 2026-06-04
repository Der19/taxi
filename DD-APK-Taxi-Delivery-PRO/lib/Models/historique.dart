class Historique {
  final int id;
  final String senderName;
  final String receiverName;
  final String amount;
  final String timestamp;

  Historique({
    required this.id,
    required this.senderName,
    required this.receiverName,
    required this.amount,
    required this.timestamp,
  });

  // Méthode pour convertir un objet JSON en Historique
  factory Historique.fromJson(Map<String, dynamic> json) {
    return Historique(
      id: json['id'] ?? 0,
      senderName: json['sender_name'] ?? '',
      receiverName: json['receiver_name'] ?? '',
      amount: json['amount'] ?? '',
      timestamp: json['timestamp'] ?? '',
    );
  }

  // Méthode pour convertir un Historique en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_name': senderName,
      'receiver_name': receiverName,
      'amount': amount,
      'timestamp': timestamp,
    };
  }
}
