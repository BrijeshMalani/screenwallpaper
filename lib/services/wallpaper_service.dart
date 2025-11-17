import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/wallpaper.dart';

class WallpaperService {
  static Future<List<Wallpaper>> loadWallpapers() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'lib/data/wallpapers.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> wallpapersJson = jsonData['wallpapers'] as List;
      return wallpapersJson
          .map((json) => Wallpaper.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading wallpapers: $e');
      return [];
    }
  }
}
