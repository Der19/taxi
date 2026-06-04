class DriverProfileRequest {
  final String numeroPermis;
  final String dateEmissionPermis;
  final String assurance;

  DriverProfileRequest({
    required this.numeroPermis,
    required this.dateEmissionPermis,
    required this.assurance,
  });

  Map<String, dynamic> toJson() {
    return {
      "numeroPermis": numeroPermis,
      "dateEmissionPermis": dateEmissionPermis,
      "assurance": assurance,
    };
  }
}
