import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import '../models/wallpaper.dart';
import 'wallpaper_service.dart';
import 'wallpaper_manager_service.dart';

class AutoWallpaperService {
  static const String _autoChangeEnabledKey = 'auto_change_enabled';
  static const String _autoChangeIntervalKey = 'auto_change_interval';
  static const String _lastChangedKey = 'last_changed_wallpaper_id';
  static Timer? _autoChangeTimer;

  static Future<bool> isAutoChangeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoChangeEnabledKey) ?? false;
  }

  static Future<void> setAutoChangeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoChangeEnabledKey, enabled);
    if (enabled) {
      final interval = await getAutoChangeInterval();
      if (interval != null) {
        await scheduleAutoChange(interval);
      }
    } else {
      _autoChangeTimer?.cancel();
      _autoChangeTimer = null;
    }
  }

  static Future<int?> getAutoChangeInterval() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_autoChangeIntervalKey);
  }

  static Future<void> setAutoChangeInterval(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_autoChangeIntervalKey, minutes);
    final enabled = await isAutoChangeEnabled();
    if (enabled) {
      await scheduleAutoChange(minutes);
    }
  }

  static Future<String?> getLastChangedWallpaperId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastChangedKey);
  }

  static Future<void> setLastChangedWallpaperId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastChangedKey, id);
  }

  static Future<void> scheduleAutoChange(int intervalMinutes) async {
    _autoChangeTimer?.cancel();

    if (intervalMinutes > 0) {
      _autoChangeTimer = Timer.periodic(Duration(minutes: intervalMinutes), (
        timer,
      ) async {
        await changeWallpaperAutomatically();
      });
    }
  }

  static Future<void> changeWallpaperAutomatically() async {
    try {
      final wallpapers = await WallpaperService.loadWallpapers();
      if (wallpapers.isEmpty) return;

      final lastId = await getLastChangedWallpaperId();
      List<Wallpaper> availableWallpapers = wallpapers;

      if (lastId != null) {
        availableWallpapers = wallpapers.where((w) => w.id != lastId).toList();
        if (availableWallpapers.isEmpty) {
          availableWallpapers = wallpapers;
        }
      }

      final randomWallpaper =
          availableWallpapers[DateTime.now().millisecondsSinceEpoch %
              availableWallpapers.length];

      await WallpaperManagerService.setWallpaper(
        randomWallpaper.url,
        WallpaperLocation.both,
      );

      await setLastChangedWallpaperId(randomWallpaper.id);
    } catch (e) {
      print('Error in auto wallpaper change: $e');
    }
  }
}
