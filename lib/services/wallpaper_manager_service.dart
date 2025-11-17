import 'package:wallpaper_manager_flutter/wallpaper_manager_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';

enum WallpaperLocation { home, lock, both }

class WallpaperManagerService {
  static Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      // For Android 13+ (API 33+), we don't need storage permission for app's own directory
      // We use app's temporary directory which doesn't require permissions
      // But we'll still try to request if the package needs it

      // Try storage permission first (for older Android versions)
      var status = await Permission.storage.status;
      if (status.isDenied) {
        status = await Permission.storage.request();
      }

      if (status.isGranted) {
        return true;
      }

      // For Android 13+, try photos permission
      if (status.isPermanentlyDenied || status.isDenied) {
        var photosStatus = await Permission.photos.status;
        if (photosStatus.isDenied) {
          photosStatus = await Permission.photos.request();
        }
        if (photosStatus.isGranted) {
          return true;
        }
      }

      // Even if permissions are denied, we can still try using app's temp directory
      // The wallpaper_manager package might work without explicit permissions
      return true; // Return true to allow attempt
    }
    return true;
  }

  static Future<String> downloadImage(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        // Use app's cache directory - no permission needed
        final directory = await getTemporaryDirectory();
        final file = File(
          '${directory.path}/wallpaper_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        await file.writeAsBytes(response.bodyBytes);
        return file.path;
      }
      throw Exception('Failed to download image: HTTP ${response.statusCode}');
    } catch (e) {
      throw Exception('Error downloading image: $e');
    }
  }

  static Future<bool> setWallpaper(
    String imageUrl,
    WallpaperLocation location,
  ) async {
    try {
      print('Starting wallpaper set process...');

      // Request permissions first (even though we use temp directory, some devices may need it)
      print('Requesting permissions...');
      await requestPermissions();

      // Download image first (uses app's temp directory, no permission needed)
      print('Downloading image from: $imageUrl');
      final filePath = await downloadImage(imageUrl);
      print('Image downloaded to: $filePath');

      // Check if file exists
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Downloaded file not found at: $filePath');
      }

      final fileSize = await file.length();
      print('File size: $fileSize bytes');

      if (fileSize == 0) {
        throw Exception('Downloaded file is empty');
      }

      int locationFlag = WallpaperManagerFlutter.homeScreen;
      switch (location) {
        case WallpaperLocation.home:
          locationFlag = WallpaperManagerFlutter.homeScreen;
          break;
        case WallpaperLocation.lock:
          locationFlag = WallpaperManagerFlutter.lockScreen;
          break;
        case WallpaperLocation.both:
          locationFlag = WallpaperManagerFlutter.bothScreens;
          break;
      }

      print('Setting wallpaper with location flag: $locationFlag');

      // Set wallpaper - this should work without storage permission
      // as we're using app's temporary directory
      final wallpaperManager = WallpaperManagerFlutter();

      // Try to set wallpaper - catch any platform exceptions
      // IMPORTANT: Pass File object, not String path
      bool result;
      try {
        result = await wallpaperManager.setWallpaper(file, locationFlag);
      } on PlatformException catch (e) {
        print('PlatformException: ${e.code} - ${e.message}');
        throw Exception('Platform error: ${e.message ?? e.code}');
      } catch (e) {
        print('Exception from setWallpaper: $e');
        rethrow;
      }

      print('WallpaperManager result: $result');

      if (!result) {
        throw Exception(
          'WallpaperManager returned false - wallpaper may not have been set',
        );
      }

      return result;
    } catch (e) {
      print('Error setting wallpaper: $e');
      print('Error type: ${e.runtimeType}');
      rethrow; // Re-throw to get better error messages
    }
  }
}
