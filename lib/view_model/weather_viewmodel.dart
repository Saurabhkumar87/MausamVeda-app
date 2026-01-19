import 'package:flutter/material.dart';
import 'package:mausamveda/model/air_quality_model.dart';
import 'dart:io';

import '../model/forecast_model.dart';
import '../model/weather_model.dart';
import '../services/weather_services.dart';
import '../services/location_services.dart';

class WeatherViewmodel extends ChangeNotifier {
  final WeatherServices weatherService = WeatherServices();
  WeatherModel? weather;
  AirQualityModel? airQuality;
  List<ForecastModel> forecast = [];
  bool loading = false;
  String? error = "";

  String currentCity = "";

  Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup("google.com");
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // App open → load GPS weather
  Future<void> loadByLocation() async {
    loading = true;
    error = "";
    notifyListeners();

    final hasInternet = await _hasInternet();
    if (!hasInternet) {
      loading = false;
      error = "no_internet";
      notifyListeners();
      return;
    }

    try {
      final position = await LocationService.getCurrentLocation();

      weather = await WeatherServices.fetchByLatLon(
          position.latitude, position.longitude);

      forecast = await WeatherServices.fetchForecastByLatLon(
          position.latitude, position.longitude);
      // 🔥 AQI FOR LOCATION
      airQuality = await WeatherServices.fetchAirQuality(
        position.latitude,
        position.longitude,
      );

    } catch (e) {
      error = "location_failed";
      weather = null;
      airQuality = null;
    }

    loading = false;
    notifyListeners();
  }


  // Search city
  Future<void> searchCity(String city) async {
    loading = true;
    error = null;
    notifyListeners();

    final hasInternet = await _hasInternet();
    if (!hasInternet) {
      loading = false;
      error = "no_internet";
      notifyListeners();
      return;
    }

    try {
      weather = await WeatherServices.fetchWeather(city);
      forecast = await WeatherServices.fetchForecast(city);

      airQuality = await WeatherServices.fetchAirQuality(
        weather!.lat,
        weather!.lon,
      );
    } catch (e) {
      error = "city_not_found";
      weather = null;
      forecast = [];
      airQuality = null;
    }

    loading = false;
    notifyListeners();
  }



  // City loader
  // Future<void> _loadCityWeather() async {
  //   final hasInternet = await _hasInternet();
  //   if (!hasInternet) {
  //     error = "no_internet";
  //     notifyListeners();
  //     return;
  //   }
  //
  //   try {
  //     loading = true;
  //     error = "";
  //     notifyListeners();
  //
  //     weather = await WeatherServices.fetchWeather(currentCity);
  //     forecast = await WeatherServices.fetchForecast(currentCity);
  //     // 🔥 AQI CALL (THIS WAS MISSING)
  //     airQuality = await WeatherServices.fetchAirQuality(
  //       weather!.lat,
  //       weather!.lon,
  //     );
  //     print("AQI => ${airQuality?.aqi}");
  //
  //   } catch (e) {
  //     error = "city_not_found";
  //     weather = null;
  //     forecast = [];
  //     airQuality = null;
  //   }
  //
  //   loading = false;
  //   notifyListeners();
  // }
  Map<String, double> getTodayMinMax() {
    if (forecast.isEmpty) {
      return {"min": 0, "max": 0};
    }

    final today = DateTime.now();

    final todayTemps = forecast.where((f) {
      return f.dateTime.year == today.year &&
          f.dateTime.month == today.month &&
          f.dateTime.day == today.day;
    }).map((f) => f.temp).toList();

    if (todayTemps.isEmpty) {
      return {"min": 0, "max": 0};
    }

    return {
      "min": todayTemps.reduce((a, b) => a < b ? a : b),
      "max": todayTemps.reduce((a, b) => a > b ? a : b),
    };
  }

}
