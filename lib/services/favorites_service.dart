import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FavoritesService {
  static const String _favoritesKey = 'favorite_wallpapers';

  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getString(_favoritesKey);
    if (favoritesJson != null) {
      final List<dynamic> favorites = json.decode(favoritesJson);
      return favorites.cast<String>();
    }
    return [];
  }

  static Future<bool> isFavorite(String wallpaperId) async {
    final favorites = await getFavorites();
    return favorites.contains(wallpaperId);
  }

  static Future<void> toggleFavorite(String wallpaperId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    if (favorites.contains(wallpaperId)) {
      favorites.remove(wallpaperId);
    } else {
      favorites.add(wallpaperId);
    }

    await prefs.setString(_favoritesKey, json.encode(favorites));
  }

  static Future<void> removeFavorite(String wallpaperId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.remove(wallpaperId);
    await prefs.setString(_favoritesKey, json.encode(favorites));
  }
}
