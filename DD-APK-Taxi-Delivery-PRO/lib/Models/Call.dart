// models/call.dart
class Call {
  final int id;
  final String callerEmail;
  final String receiver; // Numéro de téléphone selon ton JSON
  final DateTime? startTime;
  final DateTime? endTime;
  final String? duration;
  final String? status;
  final int? caller; // ID du caller
  final int? receiverUser; // ID du receiver_user

Call({
  required this.id,
  required this.callerEmail,
  required this.receiver,
  this.startTime,
  this.endTime,
  this.duration,
  this.status,
  this.caller,
  this.receiverUser,
  });

factory Call.fromJson(Map<String, dynamic> json) {
return Call(
  id: json['id'],
  callerEmail: json['caller_email'] as String, // Correspond à ton JSON
  receiver: json['receiver'] ,
  startTime: json['start_time'] != null
  ? DateTime.parse(json['start_time'])
      : null,
  endTime: json['end_time'] != null
  ? DateTime.parse(json['end_time'])
      : null,
  duration: json['duration'] as String?,
  status: json['status'] as String?, // Utilise le status de l'API
  caller: json['caller'] as int?,
  receiverUser: json['receiver_user'] as int?,
);
}

Map<String, dynamic> toJson() {
return {
  'id': id,
  'caller_email': callerEmail,
  'receiver': receiver,
  'start_time': startTime?.toIso8601String(),
  'end_time': endTime?.toIso8601String(),
  'duration': duration,
  'status': status,
  'caller': caller,
  'receiver_user': receiverUser,
};
}

// Helper pour déterminer si l'appel est terminé
bool get isFinished => endTime != null;

// Helper pour obtenir un status lisible
String get readableStatus {
switch (status?.toLowerCase()) {
case 'ringing':
return 'Sonnerie';
case 'ongoing':
return 'En cours';
case 'ended':
return 'Terminé';
case 'missed':
return 'Manqué';
default:
return status ?? "inconnu";
}
}
}