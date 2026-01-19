import 'package:flutter/material.dart';
import '../model/forecast_model.dart';

class ForecastList extends StatelessWidget {
  final List<ForecastModel> list;

  const ForecastList({super.key, required this.list});

  // Get unique days from forecast list
  List<ForecastModel> _getDailyForecast() {
    final Map<String, ForecastModel> dailyForecast = {};

    for (final forecast in list) {
      final key =
          "${forecast.dateTime.year}-${forecast.dateTime.month}-${forecast.dateTime.day}";

      // Prefer midday forecast
      if (!dailyForecast.containsKey(key) ||
          forecast.dateTime.hour == 12) {
        dailyForecast[key] = forecast;
      }

      if (dailyForecast.length >= 7) break;
    }

    return dailyForecast.values.toList();
  }


  String _getDayName(DateTime date, int index) {
    if (index == 0) return 'Today';
    if (index == 1) return 'Tomorrow';

    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return weekdays[date.weekday % 7];
  }

  String _getFormattedDate(DateTime date) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return "${date.day} ${months[date.month - 1]}";
  }


  @override
  Widget build(BuildContext context) {
    // Get daily forecast (one per day)
    final dailyForecast = _getDailyForecast();
    final displayCount = dailyForecast.length > 8 ? 8 : dailyForecast.length;

    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayCount,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemBuilder: (context, index) {
          final forecast = dailyForecast[index];
          final isToday = index == 0;

          return Container(
            width: 120,
            margin: EdgeInsets.only(right: index < displayCount - 1 ? 12 : 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(isToday ? 0.25 : 0.15),
                  Colors.white.withOpacity(isToday ? 0.15 : 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(isToday ? 0.3 : 0.15),
                width: isToday ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Day
                Text(
                  _getDayName(forecast.dateTime, index),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                // Date
                Text(
                  _getFormattedDate(forecast.dateTime),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),

                const SizedBox(height: 8),

                // Icon
                Container(
                  width: 40,
                  height: 40,
                  child: Image.network(
                    "https://openweathermap.org/img/wn/${forecast.icon}.png",
                    width: 35,
                    height: 35,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.wb_sunny,
                        size: 28,
                        color: Colors.white.withOpacity(0.8),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),

                // Temperature
                Text(
                  '${forecast.temp.toInt()}°C',
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}