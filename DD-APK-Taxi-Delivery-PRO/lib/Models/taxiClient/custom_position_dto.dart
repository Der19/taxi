class CustumPostionDto {
  double latitude;
  double longitude;
  String ? adresse;
  String ? origin ;
  String? country;

  CustumPostionDto({
    required this.latitude,
    required this.longitude,
    this.adresse,
    this.origin,
    this.country
  });

  @override
  String toString() {
    return 'CustumPostionDto(lat: $latitude, lng: $longitude)';
  }


}
