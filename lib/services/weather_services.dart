import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mausamveda/model/air_quality_model.dart';
import '../model/weather_model.dart';
import '../model/forecast_model.dart';

class WeatherServices {
  static const String apiKey = "7bb29843a87d8a0e75eb538d8c648fab";

  // City based weather
  static Future<WeatherModel> fetchWeather(String city) async {
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric");

    final res = await http.get(url);
    if (res.statusCode == 200) {
      return WeatherModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("City weather failed");
    }
  }

  // Lat Long based weather (GPS)
  static Future<WeatherModel> fetchByLatLon(double lat, double lon) async {
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric");

    final res = await http.get(url);
    if (res.statusCode == 200) {
      return WeatherModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Location weather failed");
    }
  }

  // City based forecast
  static Future<List<ForecastModel>> fetchForecast(String city) async {
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric");

    final res = await http.get(url);
    final data = jsonDecode(res.body);
    final List list = data['list'];
    return list.map((e) => ForecastModel.fromJson(e)).toList();
  }

  // Lat Long based forecast
  static Future<List<ForecastModel>> fetchForecastByLatLon(double lat, double lon) async {
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric");

    final res = await http.get(url);
    final data = jsonDecode(res.body);
    final List list = data['list'];
    return list.map((e) => ForecastModel.fromJson(e)).toList();
  }
   //air quality(lat/lon)
// ✅ AIR QUALITY (LAT LON)
  static Future<AirQualityModel> fetchAirQuality(double lat, double lon) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$apiKey",
    );

    final res = await http.get(url);

    if (res.statusCode == 200) {
      return AirQualityModel.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Air quality failed");
    }
  }

}
