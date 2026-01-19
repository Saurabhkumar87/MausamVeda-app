import 'package:flutter/material.dart';
import 'package:mausamveda/services/inrernet_service.dart';
import 'package:mausamveda/view_model/weather_viewmodel.dart';
import 'package:mausamveda/views/no_internet_screen.dart';
import 'package:mausamveda/views/weather_views.dart';
import 'package:provider/provider.dart';

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool _loaded = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: NetworkService.internetStream,
      builder: (context, snapshot) {
        final hasInternet = snapshot.data ?? true;

        if (!hasInternet) {
          _loaded = false;
          return const NoInternetScreen();
        }

        if (!_loaded) {
          _loaded = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<WeatherViewmodel>().loadByLocation(); // 👈 FIX
          });
        }

        return const WeatherScreen();
      },
    );
  }
}
