import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:mausamveda/ad_helper.dart';
import 'package:mausamveda/utils/indian_statesandcities.dart';
import 'package:mausamveda/utils/search_location_screen.dart';
import 'package:mausamveda/view_model/favourite_view_model.dart';
import 'package:mausamveda/views/favourite_weather_screen.dart';
import 'package:mausamveda/views/hourly_forecast_list.dart';
import 'package:mausamveda/views/weather_details_screen.dart';
import 'package:provider/provider.dart';
import '../services/in_app_update_service.dart';
import '../view_model/weather_viewmodel.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final GlobalKey<AnimatedListState> _favListKey =
  GlobalKey<AnimatedListState>();

  List<String> stateSuggestions = [];
  List<String> getStateSuggestions(String query) {
    if (query.isEmpty) return [];

    return indianStatesAndCities
        .where((state) =>
        state.toLowerCase().startsWith(query.toLowerCase()))
        .toList();
  }

  BannerAd? bottomBanner;
  BannerAd? inlineBanner;
  bool bottomLoaded = false;
  bool inlineLoaded = false;
  final TextEditingController _cityController = TextEditingController();
  @override
  void initState() {
    super.initState();
    Provider.of<WeatherViewmodel>(context, listen: false).loadByLocation();
    InAppUpdateService.checkForUpdate();

    // 🔥 Bottom Banner
    bottomBanner = BannerAd(
      size: AdSize.banner,
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => bottomLoaded = true),
        onAdFailedToLoad: (ad, error) {
          print("❌ Bottom Ad failed: $error");
          ad.dispose();
        },
      ),
    )..load();

    // 🔥 Inline Banner
    // inlineBanner = BannerAd(
    //   size: AdSize.banner,
    //   adUnitId: AdHelper.bannerAdUnitId,
    //   request: const AdRequest(),
    //   listener: BannerAdListener(
    //     onAdLoaded: (_) => setState(() => inlineLoaded = true),
    //     onAdFailedToLoad: (ad, error) {
    //       print("❌ Inline Ad failed: $error");
    //       ad.dispose();
    //     },
    //   ),
    // )..load();
  }
  @override
  void dispose() {
    bottomBanner?.dispose();
    inlineBanner?.dispose();
    super.dispose();
  }
  String _getAqiText(int aqi) {
    switch (aqi) {
      case 1:
        return "Good";
      case 2:
        return "Fair";
      case 3:
        return "Moderate";
      case 4:
        return "Poor";
      case 5:
        return "Very Poor";
      default:
        return "Unknown";
    }
  }
  Color _getAqiColor(int aqi) {
    switch (aqi) {
      case 1:
        return const Color(0xFF4CAF50);
      case 2:
        return const Color(0xFF8BC34A);
      case 3:
        return const Color(0xFFFFC107);
      case 4:
        return const Color(0xFFFF7043);
      case 5:
        return const Color(0xFFE53935);
      default:
        return const Color(0xFFB0BEC5);
    }
  }

  String _getDayOfWeek(int offset) {
    final weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final today = DateTime.now();
    final targetDate = today.add(Duration(days: offset));
    return weekdays[targetDate.weekday % 7];
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${now.day} ${months[now.month - 1]}';
  }

  String _getFullDayName(int offset) {
    final weekdays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    final today = DateTime.now();
    final targetDate = today.add(Duration(days: offset));
    return weekdays[targetDate.weekday % 7];
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WeatherViewmodel>();
    final minMax = vm.getTodayMinMax();
    final favVM = context.watch<FavouriteViewModel>();


    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      bottomNavigationBar: bottomLoaded
          ? SizedBox(
        height: bottomBanner!.size.height.toDouble(),
        child: AdWidget(ad: bottomBanner!),
      )
          : const SizedBox(),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),

                // 👇 YAHI PE YE CODE LAGANA HAI
                child: GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SearchLocationScreen(),
                      ),
                    );

                    if (result != null && result is String) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider(
                            create: (_) => WeatherViewmodel(), // 🔥 NEW VM
                            child: LocationDetailScreen(
                              locationName: result,
                            ),
                          ),
                        ),
                      );
                    }
                  },

                  child: AbsorbPointer(
                    child: TextField(
                      controller: _cityController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Search state or city...",
                        hintStyle: TextStyle(color: Colors.white60),
                        prefixIcon: const Icon(Icons.search, color: Colors.white70),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // ❤️ FAVOURITE LOCATIONS (POSITION FIXED)
            if (favVM.favourites.isNotEmpty)
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: favVM.favourites.length,
                  itemBuilder: (context, index) {
                    final fav = favVM.favourites[index];
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Stack(
                        key: ValueKey(fav.name),
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChangeNotifierProvider(
                                    create: (_) => WeatherViewmodel(), // 🔥 NEW INSTANCE
                                    child: FavouriteWeatherDetailScreen(
                                      cityName: fav.name,
                                    ),
                                  ),
                                ),
                              );

                            },
                            child: Container(
                              width: 160,
                              margin: const EdgeInsets.all(8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.location_on, color: Colors.white),
                                  const SizedBox(height: 8),
                                  Text(
                                    fav.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Text(
                                    "Tap to view",
                                    style: TextStyle(color: Colors.white60),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // ❌ REMOVE ICON
                          Positioned(
                            top:12,
                            right:12 ,
                            child: GestureDetector(
                              onTap: () {
                                context
                                    .read<FavouriteViewModel>()
                                    .removeFavourite(fav.name);
                              },
                              child: const Icon(
                                Icons.close,
                                color: Colors.white70,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );


                  },
                ),
              ),

            if (inlineLoaded)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                alignment: Alignment.center,
                width: inlineBanner!.size.width.toDouble(),
                height: inlineBanner!.size.height.toDouble(),
                child: AdWidget(ad: inlineBanner!),
              ),
            // Loading
            if (vm.loading)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 20),
                      Text(
                        'Loading weather...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            // Error
            else if (vm.error == "city_not_found")
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 80,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'City not found',
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Please try another city',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              )

            // Weather Data
            else if (vm.weather != null)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                       // CITY + DATE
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

                        // Weather Icon Center - WhatsApp screenshot के अनुसार
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Weather Icon
                              Image.network(
                                "https://openweathermap.org/img/wn/${vm.weather!.icon}@4x.png",
                                height: 140,
                                width: 140,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.wb_sunny,
                                    size: 120,
                                    color: Colors.white.withOpacity(0.8),
                                  );
                                },
                              ),

                              // Temperature (बड़ा)
                              Text(
                                "${vm.weather!.temp.toInt()}°",
                                style: const TextStyle(
                                  fontSize: 56,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          //    const SizedBox(height: 10),
                              // Weather Status with Min/Max Temperature
                              // WhatsApp screenshot: "Fog 7° / 20°"
                              Text(
                                "${vm.weather!.description}",
                                   // " ${minMax['min']!.toInt()}°C /${minMax['max']!.toInt()}°C",

                                style: TextStyle(
                                  fontSize: 25,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Weather Details Card
                        Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildWeatherDetail(
                                    icon: Icons.thermostat,
                                    title: "Min/Max",
                                    value: "${minMax['min']!.toInt()}°C/${minMax['max']!.toInt()}°C",
                                  ),
                                  _buildWeatherDetail(
                                    icon: Icons.water_drop,
                                    title: "Humidity",
                                    value: "${vm.weather!.humidity}%",
                                  ),
                                  _buildWeatherDetail(
                                    icon: Icons.air,
                                    title: "Wind",
                                    value: "${vm.weather!.windSpeed} km/h",
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Air Quality Card
                        if (vm.airQuality != null)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            padding: const EdgeInsets.all(16),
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
                                  "Air quality",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      //"${vm.airQuality!.aqi} - ${_getAqiText(vm.airQuality!.aqi)}",
                                      "${_getAqiText(vm.airQuality!.aqi)}",
                                      style: TextStyle(
                                        fontSize: 24,
                                        color: _getAqiColor(vm.airQuality!.aqi),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Severe",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: _getAqiColor(vm.airQuality!.aqi),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "PM2.5: ${vm.airQuality!.pm2_5.toStringAsFixed(1)}",
                                      style: const TextStyle(color: Colors.white70),
                                    ),
                                    Text(
                                      "PM10: ${vm.airQuality!.pm10.toStringAsFixed(1)}",
                                      style: const TextStyle(color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                        // Hourly Forecast Card
                        Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Hourly Forecast",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (vm.forecast.isNotEmpty)
                                HourlyForecastList(list: vm.forecast),
                            ],
                          ),
                        ),

                        // Daily Forecast Card (7 Days)
                        Container(
                          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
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
                              if (vm.forecast.isNotEmpty)
                                _buildSevenDayForecast(vm),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetail({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSevenDayForecast(WeatherViewmodel vm) {
    // Take 7 days for forecast (adjust based on available data)
    final forecastDays = vm.forecast.take(7).toList();

    return Column(
      children: forecastDays.asMap().entries.map((entry) {
        final index = entry.key;
        final forecast = entry.value;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Day Name
              SizedBox(
                width: 80,
                child: Text(
                  index == 0
                      ? "Today"
                      : index == 1
                      ? "Tomorrow"
                      : _getDayOfWeek(index),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Weather Icon
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Image.network(
                  "https://openweathermap.org/img/wn/${forecast.icon}@2x.png",
                  height: 32,
                  width: 32,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.wb_sunny,
                      color: Colors.white.withOpacity(0.8),
                      size: 24,
                    );
                  },
                ),
              ),

              // Temperature Range
              SizedBox(
                width: 100,
                child: Text(
                  "${forecast.minTemp.toInt()}° / ${forecast.maxTemp.toInt()}°",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // Weather Description
              Expanded(
                child: Text(
                  forecast.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}