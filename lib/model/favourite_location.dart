class FavouriteLocation {
  final String name;
  final double? lat;
  final double? lon;

  FavouriteLocation({
    required this.name,
    required this.lat,
    required this.lon,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'lat': lat,
    'lon': lon,
  };

  factory FavouriteLocation.fromJson(Map<String, dynamic> json) {
    return FavouriteLocation(
      name: json['name'],
      lat: json['lat'],
      lon: json['lon'],
    );
  }
}
