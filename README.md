# ScreenSaverWallPro

A beautiful Flutter application for browsing and setting wallpapers with auto-change functionality.

## Features

- 🖼️ **Beautiful Wallpaper Gallery**: Browse through a curated collection of high-quality wallpapers
- ❤️ **Favorites**: Save your favorite wallpapers for quick access
- 🎨 **Modern UI**: Material 3 design with dark theme and smooth animations
- 📱 **Set Wallpapers**: Set images as Home Screen, Lock Screen, or Both
- ⬇️ **Download**: Download wallpapers to your device
- ⏰ **Auto-Change**: Automatically change wallpapers at intervals (5min, 10min, 30min, 1hr)
- 🔄 **Swipe Navigation**: Swipe through wallpapers in fullscreen view
- 🎯 **Responsive**: Works on phones and tablets

## Screenshots

- **Home Screen**: Grid view of wallpapers with favorite toggle
- **Fullscreen Preview**: View wallpapers in fullscreen with zoom support
- **Settings**: Configure auto-change intervals

## Getting Started

### Prerequisites

- Flutter 3.x (latest stable)
- Android Studio / VS Code with Flutter extensions
- Android SDK (for Android development)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd ScreenSaverWallPro
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── data/
│   └── wallpapers.json      # Wallpaper data (local JSON)
├── models/
│   └── wallpaper.dart       # Wallpaper model
├── screens/
│   ├── splash_screen.dart   # Splash screen
│   ├── home_screen.dart     # Main grid view
│   ├── fullscreen_preview_screen.dart  # Fullscreen view
│   └── auto_wallpaper_settings_screen.dart  # Settings
├── widgets/
│   └── wallpaper_grid_item.dart  # Grid item widget
├── services/
│   ├── wallpaper_service.dart  # Load wallpapers
│   ├── favorites_service.dart  # Manage favorites
│   ├── wallpaper_manager_service.dart  # Set wallpapers
│   └── auto_wallpaper_service.dart  # Auto-change logic
├── theme/
│   └── app_theme.dart       # Theme configuration
└── utils/
    └── constants.dart       # App constants
```

## Dependencies

- `wallpaper_manager_flutter`: Set wallpapers on device
- `shared_preferences`: Store favorites and settings
- `cached_network_image`: Efficient image loading
- `http`: Download images
- `path_provider`: File system access
- `permission_handler`: Request permissions

## Permissions

The app requires the following permissions:
- Internet (to load images)
- Storage (to save downloaded images)
- Set Wallpaper (to set wallpapers)

## Features in Detail

### Home Screen
- 3-column grid layout
- Pull to refresh
- Favorite filter toggle
- Settings access

### Fullscreen Preview
- Swipe between wallpapers
- Pinch to zoom
- Set as Home/Lock/Both
- Download option
- Favorite toggle

### Auto-Change Settings
- Enable/disable auto-change
- Select interval (5min, 10min, 30min, 1hr)
- Works while app is running

## Notes

- Auto-change feature works while the app is running (uses Timer)
- For true background auto-change, consider implementing a background service
- Wallpapers are loaded from local JSON file (can be replaced with API)
- Images are cached for offline viewing

## License

This project is created for educational purposes.

## Author

ScreenSaverWallPro - Flutter Wallpaper App
