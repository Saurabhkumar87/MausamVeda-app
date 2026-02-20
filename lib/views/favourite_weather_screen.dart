import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/favourite_location.dart';
import '../view_model/weather_viewmodel.dart';
import '../view_model/favourite_view_model.dart';
import '../views/hourly_forecast_list.dart';

class FavouriteWeatherDetailScreen extends StatefulWidget {
  final String cityName;

  const FavouriteWeatherDetailScreen({
    super.key,
    required this.cityName,
  });

  @override
  State<FavouriteWeatherDetailScreen> createState() =>
      _FavouriteWeatherDetailScreenState();
}

class _FavouriteWeatherDetailScreenState
    extends State<FavouriteWeatherDetailScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherViewmodel>().searchCity(widget.cityName);
    });
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${now.day} ${months[now.month - 1]}';
  }

  String _getDayOfWeek(int offset) {
    final days = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
    final date = DateTime.now().add(Duration(days: offset));
    return days[date.weekday % 7];
  }

  Color _getAqiColor(int aqi) {
    switch (aqi) {
      case 1: return const Color(0xFF4CAF50);
      case 2: return const Color(0xFF8BC34A);
      case 3: return const Color(0xFFFFC107);
      case 4: return const Color(0xFFFF7043);
      case 5: return const Color(0xFFE53935);
      default: return Colors.grey;
    }
  }

  String _getAqiText(int aqi) {
    switch (aqi) {
      case 1: return "Good";
      case 2: return "Fair";
      case 3: return "Moderate";
      case 4: return "Poor";
      case 5: return "Very Poor";
      default: return "Unknown";
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WeatherViewmodel>();
    final favVM = context.watch<FavouriteViewModel>();
    final minMax = vm.getTodayMinMax();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        automaticallyImplyLeading: true, // 🔙 back arrow auto
        backgroundColor: Colors.black.withOpacity(0.25),
        elevation: 0,
        centerTitle: true,

        title: const Text(
          "Favourite Location",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),

        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (vm.weather != null && vm.error == null)
            IconButton(
              icon: Icon(
                favVM.isFavourite(vm.weather!.city)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: Colors.redAccent,
              ),
              onPressed: () {
                final city = vm.weather!.city;
                final alreadyFav = favVM.isFavourite(city);

                favVM.toggleFavourite(
                  FavouriteLocation(
                    name: city,
                    lat: vm.weather!.lat,
                    lon: vm.weather!.lon,
                  ),
                );

                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        alreadyFav
                            ? "Location removed from favourites"
                            : "Location added to favourites",
                      ),
                      backgroundColor:
                      alreadyFav ? Colors.redAccent : Colors.green,
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    )

                );
              },
            ),
        ],

        // 🔥 BOTTOM BORDER / SHADOW EFFECT
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.15),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),


      body: vm.loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : vm.weather == null
          ? const Center(
        child: Text("No Data", style: TextStyle(color: Colors.white)),
      )
          : SingleChildScrollView(
        child: Column(
          children: [
            /// 📍 CITY + DATE
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: 25,
                  ),
                  const SizedBox(width: 8),

                  // 🔥 CITY (takes remaining space but limited to 1 line)
                  Expanded(
                    child: Text(
                      vm.weather!.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // 🔥 PUSH DATE TO RIGHT
                  const SizedBox(width: 8),

                  // 🔥 DATE (fixed position)
                  Text(
                    _getFormattedDate(),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),


            SizedBox(height: 20,),
            /// 🌤 ICON + TEMP
            Image.network(
              "https://openweathermap.org/img/wn/${vm.weather!.icon}@4x.png",
              height: 140,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.wb_sunny, size: 120, color: Colors.white),
            ),
             SizedBox(height: 15,),
            Text(
              "${vm.weather!.temp.toInt()}°",
              style: const TextStyle(
                  fontSize: 56,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
SizedBox(height: 12,),
            Text(
              vm.weather!.description,
              style: TextStyle(
                  fontSize: 22,
                  color: Colors.white.withOpacity(0.9)),
            ),

            /// 📊 WEATHER DETAILS
            _glassCard(
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _detail(Icons.thermostat,
                      "Min/Max",
                      "${minMax['min']!.toInt()}° / ${minMax['max']!.toInt()}°"),
                  _detail(Icons.water_drop,
                      "Humidity",
                      "${vm.weather!.humidity}%"),
                  _detail(Icons.air,
                      "Wind",
                      "${vm.weather!.windSpeed} km/h"),
                ],
              ),
            ),

            /// 🌫 AIR QUALITY (FULL WIDTH FIXED)
            if (vm.airQuality != null)
              Container(
                width: double.infinity, // 🔥 IMPORTANT
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getAqiColor(vm.airQuality!.aqi).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getAqiColor(vm.airQuality!.aqi).withOpacity(0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Air Quality",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getAqiText(vm.airQuality!.aqi),
                      style: TextStyle(
                        fontSize: 26,
                        color: _getAqiColor(vm.airQuality!.aqi),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "PM2.5 ${vm.airQuality!.pm2_5.toStringAsFixed(1)}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          "PM10 ${vm.airQuality!.pm10.toStringAsFixed(1)}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            /// ⏰ HOURLY
            _glassCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Hourly Forecast",
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                  const SizedBox(height: 12),
                  HourlyForecastList(list: vm.forecast),
                ],
              ),
            ),

            /// 📅 7 DAY FORECAST (FIXED)
            _glassCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "7-Day Forecast",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...vm.forecast.take(7).toList().asMap().entries.map((e) {
                    final index = e.key;
                    final f = e.value;

                    String dayName;
                    if (index == 0) {
                      dayName = "Today";
                    } else if (index == 1) {
                      dayName = "Tomorrow";
                    } else {
                      dayName = _getDayOfWeek(index);
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          // DAY NAME FIX WIDTH
                          SizedBox(
                            width: 90,
                            child: Text(
                              dayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          // ICON
                          Image.network(
                            "https://openweathermap.org/img/wn/${f.icon}@2x.png",
                            height: 30,
                            width: 30,
                          ),

                          const Spacer(),

                          // TEMP
                          Text(
                            "${f.minTemp.toInt()}° / ${f.maxTemp.toInt()}°",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String title, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(height: 4),
        Text(title,
            style: TextStyle(color: Colors.white.withOpacity(0.7))),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _glassCard(Widget child) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: child,
    );
  }
}
