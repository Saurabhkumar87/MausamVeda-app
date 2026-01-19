import 'package:flutter/material.dart';
import 'package:mausamveda/model/favourite_location.dart';
import 'package:provider/provider.dart';
import '../view_model/weather_viewmodel.dart';
import '../view_model/favourite_view_model.dart';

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

    /// 🔥 Yaha main screen ka VM touch nahi hoga
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherViewmodel>().searchCity(widget.cityName);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WeatherViewmodel>();
    final favVM = context.watch<FavouriteViewModel>();

    final isFav = favVM.isFavourite(widget.cityName);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.cityName),
        actions: [
          IconButton(
            icon: Icon(
              favVM.isFavourite(widget.cityName)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.redAccent,
            ),
            onPressed: () {
              favVM.toggleFavourite(
                FavouriteLocation(name: widget.cityName, lat: null, lon: null),
              );
            },
          ),

        ],
      ),

      body: vm.loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : vm.weather == null
          ? const Center(
        child: Text(
          "No data",
          style: TextStyle(color: Colors.white),
        ),
      )
          : SingleChildScrollView(
        child: Column(
          children: [
            Center(child: Text("data found kal Ui set krenge ")),
            /// 👉 Yaha tum apna SAME weather UI paste kar sakte ho
            /// (temperature, AQI, hourly, 7-day forecast etc.)
          ],
        ),
      ),
    );
  }
}
