class Transaction {
  final String id;
  final String transactionType;
  final String? senderName;
  final String? senderPhone;
  final String? receiverName;
  final String? senderPhoneNumber;
  final String? receiverPhoneNumber;
  final String? type;
  final String? status;
  final String? timestamp;
  final String? amount;
  final String? commission;
  final String? soldeEnvoyeurRestant;
  final String? soldeReceveurRestant;
  final String? receiverId;

  Transaction({
    required this.id,
    required this.transactionType,
    this.senderName,
    this.senderPhone,
    this.receiverName,
    this.senderPhoneNumber,
    this.receiverPhoneNumber,
    this.type,
    this.status,
    this.timestamp,
    this.amount,
    this.commission,
    this.soldeEnvoyeurRestant,
    this.soldeReceveurRestant,
    this.receiverId,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    String? type = json['transactionType']?.toString().toLowerCase();
    print("Transaction type brut: ${json['transactionType']}");

    // Liste des types de transaction connus
    List<String> typesValides = ['transfer', 'deposit', 'withdrawal', 'payment'];

    // Si le type n'est pas dans la liste, on garde "inconnu"
    String finalType = (type != null && typesValides.contains(type))
        ? type
        : 'inconnu';

    return Transaction(
      id: json['id'].toString(),
      transactionType: finalType,
      senderName: json['sender_name'],
      senderPhone: json['sender_phone'],
      receiverName: json['receiver_name'],
      senderPhoneNumber: json['sender_phone_number'],
      receiverPhoneNumber: json['receiver_phone_number'],
      timestamp: json['timestamp'],
      amount: json['amount']?.toString(),
      type: json['transaction_type'],
      status: json['status'],
      commission: json['commission']?.toString(),
      soldeEnvoyeurRestant: json['soldeEnvoyeurRestant']?.toString(),
      soldeReceveurRestant: json['soldeReceveurRestant']?.toString(),
      receiverId: json['receiverId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transactionType': transactionType,
      'senderName': senderName,
      'senderPhone': senderPhone,
      'receiverName': receiverName,
      'receiverPhoneNumber': receiverPhoneNumber,
      'timestamp': timestamp,
      'type': type,
      'status': status,
      'amount': amount,
      'commission': commission,
      'soldeEnvoyeurRestant': soldeEnvoyeurRestant,
      'soldeReceveurRestant': soldeReceveurRestant,
      'receiverId': receiverId,
    };
  }

  @override
  String toString() {
    return 'Transaction(id: $id, type: $transactionType, sender: $senderName, receiver: $receiverName, amount: $amount)';

  }
}
