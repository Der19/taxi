class LocationUpdateDto {
  String messageType;
  double latitude;
  double longitude;
  double? heading;
  int phone;
  String timestamp;

  LocationUpdateDto({
    required this.messageType,
    required this.latitude,
    required this.longitude,
    required this.phone,
    this.heading,
    String? timestamp,
  }) : timestamp = timestamp ?? DateTime.now().toUtc().toIso8601String();

  factory LocationUpdateDto.fromJson(Map<String, dynamic> json) {
    return LocationUpdateDto(
      messageType: "",
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      phone: json['id'],
      timestamp: json['timestamp'],
      heading: json['heading'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message_type': messageType,
      'latitude': latitude,
      'longitude': longitude,
      'id': phone,
      'heading': heading,
      'timestamp': timestamp,
    };
  }
}
