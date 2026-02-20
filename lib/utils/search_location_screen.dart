import 'package:flutter/material.dart';
import 'package:mausamveda/utils/indian_statesandcities.dart';
import 'package:mausamveda/view_model/weather_viewmodel.dart';
import 'package:mausamveda/views/weather_details_screen.dart';
import 'package:provider/provider.dart';

class SearchLocationScreen extends StatefulWidget {
  const SearchLocationScreen({super.key});

  @override
  State<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

class _SearchLocationScreenState extends State<SearchLocationScreen> {
  final TextEditingController _controller = TextEditingController();
  List<String> suggestions = [];

  List<String> filter(String query) {
    if (query.isEmpty) return [];
    return indianStatesAndCities
        .where((e) => e.toLowerCase().startsWith(query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: Colors.black.withOpacity(0.25),
        elevation: 0,
        centerTitle: true,

        title: const Text(
          "Search Location",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),

        // 🔥 Bottom separator (AppBar & Body difference)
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

      body: Column(
        children: [

          // 🔍 SEARCH INPUT
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Type city or state",
                hintStyle: TextStyle(color: Colors.white60),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward, color: Colors.white),
                  onPressed: () {
                    final city = _controller.text.trim();
                    if (city.isNotEmpty) {
                      Navigator.pop(context, city); // 🔥 ONLY RETURN CITY
                    }
                  },
                ),



                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.12),
              ),

              onChanged: (value) {
                setState(() {
                  suggestions = filter(value);
                });
              },

              // ✅ MANUAL SEARCH HANDLE
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  Navigator.pop(context, value.trim());
                }
              },
            ),

          ),

          // 📜 SUGGESTION LIST (FULL SOLID)
          Expanded(
            child: ListView.separated(
              itemCount: suggestions.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                color: Colors.white24,
              ),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                return ListTile(
                  title: Text(
                    item,
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => WeatherViewmodel(), // 🔥 ISOLATED VM
                          child: LocationDetailScreen(
                            locationName: item,
                          ),
                        ),
                      ),
                    );

                  },

                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
