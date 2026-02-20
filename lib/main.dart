import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:mausamveda/view_model/favourite_view_model.dart';
import 'package:mausamveda/view_model/weather_viewmodel.dart';
import 'package:provider/provider.dart';
import 'app_entry.dart';
import 'views/weather_views.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherViewmodel(),
        ),
        ChangeNotifierProvider(create: (_) => FavouriteViewModel()),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: AppEntry(),   // <-- NOT WeatherScreen
      ),
    );
  }
}

