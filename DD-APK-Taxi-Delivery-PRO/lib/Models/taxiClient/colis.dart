class CommandeDetails {
  final int id;
  final double totalAmount;
  final String? boutiqueNom;
  final int nbArticles;
  final List<Map<String, dynamic>> lignes;

  CommandeDetails({
    required this.id,
    required this.totalAmount,
    this.boutiqueNom,
    required this.nbArticles,
    required this.lignes,
  });

  factory CommandeDetails.fromJson(Map<String, dynamic> json) {
    return CommandeDetails(
      id: json['id'] ?? 0,
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      boutiqueNom: json['boutique_nom'],
      nbArticles: json['nb_articles'] ?? 0,
      lignes: List<Map<String, dynamic>>.from(json['lignes'] ?? []),
    );
  }
}

class Colis {
  final int id;
  final int client;
  final String start;
  final String? end;
  final double amount;
  final String? state;
  final DateTime? created;
  final String? clientName;
  final String? driverName;
  final String? courseType;
  final String? description;
  final CommandeDetails? commandeDetails;

  Colis({
    required this.id,
    required this.client,
    required this.start,
    this.end,
    required this.amount,
    this.state,
    this.created,
    this.clientName,
    this.driverName,
    this.courseType,
    this.description,
    this.commandeDetails,
  });

  factory Colis.fromJson(Map<String, dynamic> json) {
    return Colis(
      id: json['id'] ?? 0,
      client: json['client'] ?? 0,
      start: json['start'] ?? '',
      end: json['end'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      state: json['state'] ?? '',
      created: json['created'] != null ? DateTime.tryParse(json['created']) : null,
      clientName: json['clientName'],
      driverName: json['driverName'],
      courseType: json['courseType'],
      description: json['colis'],
      commandeDetails: json['commande_details'] != null
          ? CommandeDetails.fromJson(json['commande_details'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client': client,
      'start': start,
      'end': end,
      'amount': amount,
      'state': state,
      'created': created,
      'clientName': clientName,
      'driverName': driverName,
      'courseType': courseType,
      'colis': description,
    };
  }

  @override
  String toString() {
    return "Colis(id: $id, client: $client, clientName: $clientName, start: $start, end: $end, amount: $amount, state: $state)";
  }
}
