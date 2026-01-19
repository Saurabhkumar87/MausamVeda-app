class ForecastModel {
  final DateTime dateTime;
  final String icon;
  final double temp;
  final String description;
  final double minTemp;
  final double maxTemp;

  ForecastModel({
    required this.dateTime,
    required this.icon,
    required this.temp,
    required this.description,
    required this.minTemp,
    required this.maxTemp,
  });

  // Optional: fromJson factory method
  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    final String dt = json['dt_txt'] ?? '';
    return ForecastModel(
      dateTime:dt.isNotEmpty
          ? DateTime.parse(dt)
          : DateTime.now(), // fallback (crash se bachata hai)
      icon: json['weather'][0]['icon'] ?? '',
      temp: (json['main']['temp'] ?? 0).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      minTemp: (json['main']['temp_min'] ?? 0).toDouble(),
      maxTemp: (json['main']['temp_max'] ?? 0).toDouble(),
    );
  }
}