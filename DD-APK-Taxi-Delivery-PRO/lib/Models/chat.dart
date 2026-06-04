class Chat {
  final int id;
  final List<String> participants;
  // Supprime participantIds si inutile
  final String? phoneNumber;
  final String name;
  final DateTime createdAt;

  Chat({
    required this.id,
    required this.participants,
    this.phoneNumber,
    required this.name,
    required this.createdAt,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      participants: List<String>.from(json['participants'] ?? []),
      phoneNumber: json['phone_number'],
      name: json['name'] ?? 'Sans nom',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participants': participants,
      'phone_number': phoneNumber,
      'name': name,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
