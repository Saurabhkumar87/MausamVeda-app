class WeatherModel {
  final String city;
  final double temp;
  final double minTemp;
  final double maxTemp;
  final String condition;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final double lat;
  final double lon;


  WeatherModel({
    required this.city,
    required this.temp,
    required this.minTemp,
    required this.maxTemp,
    required this.condition,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.lat,
    required this.lon,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      city: json['name'],
      temp: (json['main']['temp']).toDouble(),
      minTemp: (json['main']['temp_min']).toDouble(),
      maxTemp: (json['main']['temp_max']).toDouble(),
      condition: json['weather'][0]['main'],
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      humidity: json['main']['humidity'],
      windSpeed: (json['wind']['speed']).toDouble(),
      lat: json['coord']['lat'].toDouble(),
      lon: json['coord']['lon'].toDouble(),
    );
  }
}
