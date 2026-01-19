class AirQualityModel {
  final int aqi;
  final double pm2_5;
  final double pm10;

  AirQualityModel({
    required this.aqi,
    required this.pm2_5,
    required this.pm10,
  });

  factory AirQualityModel.fromJson(Map<String, dynamic> json) {
    return AirQualityModel(
      aqi: json['list'][0]['main']['aqi'],
      pm2_5: json['list'][0]['components']['pm2_5'].toDouble(),
      pm10: json['list'][0]['components']['pm10'].toDouble(),
    );
  }
}
