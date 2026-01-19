import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mausamveda/model/favourite_location.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavouriteViewModel extends ChangeNotifier {
  List<FavouriteLocation> _favourites = [];

  List<FavouriteLocation> get favourites => _favourites;

  FavouriteViewModel() {
    loadFavourites(); // 🔥 app start pe load
  }

  bool isFavourite(String name) {
    return _favourites.any((e) => e.name.toLowerCase() == name.toLowerCase());
  }

  Future<void> toggleFavourite(FavouriteLocation location) async {
    final index = _favourites.indexWhere(
          (e) => e.name.toLowerCase() == location.name.toLowerCase(),
    );

    if (index != -1) {
      _favourites.removeAt(index);
    } else {
      _favourites.add(location);
    }

    await saveFavourites();
    notifyListeners();
  }


  Future<void> removeFavourite(String name) async {
    _favourites.removeWhere(
          (e) => e.name.toLowerCase() == name.toLowerCase(),
    );
    await saveFavourites();
    notifyListeners();
  }

  Future<void> saveFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _favourites
        .map((e) => jsonEncode(e.toJson()))
        .toList();
    await prefs.setStringList('favourites', data);
  }

  Future<void> loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('favourites') ?? [];
    _favourites = data
        .map((e) => FavouriteLocation.fromJson(jsonDecode(e)))
        .toList();
    notifyListeners();
  }

}
