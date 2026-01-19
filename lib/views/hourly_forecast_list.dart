import 'package:flutter/material.dart';
import '../model/forecast_model.dart';

class HourlyForecastList extends StatelessWidget {
  final List<ForecastModel> list;

  const HourlyForecastList({super.key, required this.list});

  @override
  Widget build(BuildContext context) {
    final hourly = list.take(8).toList(); // next 24 hours (3h × 8)

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hourly.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = hourly[index];

          return Container(
            width: 90,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  _formatTime(item.dateTime),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                Image.network(
                  "https://openweathermap.org/img/wn/${item.icon}@2x.png",
                  height: 40,
                ),
                Text(
                  "${item.temp.toInt()}°",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    if (hour == 0) return "12 AM";
    if (hour < 12) return "$hour AM";
    if (hour == 12) return "12 PM";
    return "${hour - 12} PM";
  }
}
