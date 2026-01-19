import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/forecast_model.dart';

class ForecastService {
  static const String apiKey = "7bb29843a87d8a0e75eb538d8c648fab";

  static Future<List<ForecastModel>> fetchForecast(String city) async {
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric"
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data['list'];

      return list.map((e) => ForecastModel.fromJson(e)).toList();
    } else {
      throw Exception("Forecast failed");
    }
  }
}
