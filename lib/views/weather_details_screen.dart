import 'package:flutter/material.dart';
import 'package:mausamveda/model/favourite_location.dart';
import 'package:provider/provider.dart';
import '../view_model/weather_viewmodel.dart';
import '../view_model/favourite_view_model.dart';

class LocationDetailScreen extends StatefulWidget {
  final String locationName;

  const LocationDetailScreen({super.key, required this.locationName});

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {

  @override
  void initState() {
    super.initState();
    // 👇 YAHI ACTUAL API CALL HOGA
    context.read<WeatherViewmodel>().searchCity(widget.locationName);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WeatherViewmodel>();
    final favVM = context.watch<FavouriteViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E21),
        title: Text(widget.locationName),
        actions: [
          IconButton(
            icon: Icon(
              favVM.isFavourite(widget.locationName)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () {
              favVM.toggleFavourite(
                FavouriteLocation(
                  name: widget.locationName,
                  lat: 0,
                  lon: 0,
                ),
              );
            },
          ),
        ],
      ),

      body: vm.loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : vm.error == "city_not_found"
          ? const Center(
        child: Text(
          "City not found",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      )
          : vm.weather != null
          ?  IconButton(
        icon: Icon(
          favVM.isFavourite(widget.locationName)
              ? Icons.favorite
              : Icons.favorite_border,
          color: Colors.red,
        ),
        onPressed: () {
          favVM.toggleFavourite(
            FavouriteLocation(
              name: vm.weather!.city, // 🔥 verified city name
              lat: vm.weather!.lat,
              lon: vm.weather!.lon,
            ),
          );
        },
      )
          : const SizedBox(),
    );
  }
}
