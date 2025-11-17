import 'package:flutter/material.dart';
import '../models/wallpaper.dart';
import '../widgets/wallpaper_grid_item.dart';
import '../utils/constants.dart';
import 'fullscreen_preview_screen.dart';

class CategoryDetailScreen extends StatelessWidget {
  final String category;
  final List<Wallpaper> wallpapers;

  const CategoryDetailScreen({
    super.key,
    required this.category,
    required this.wallpapers,
  });

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'nature':
        return Colors.green;
      case 'urban':
        return Colors.blue;
      case 'abstract':
        return Colors.purple;
      case 'space':
        return Colors.deepPurple;
      case 'sky':
        return Colors.lightBlue;
      case 'ocean':
        return Colors.cyan;
      case 'beach':
        return Colors.amber;
      case 'desert':
        return Colors.orange;
      case 'road':
        return Colors.grey;
      case 'art':
        return Colors.pink;
      case 'people':
        return Colors.red;
      case 'minimal':
        return Colors.teal;
      default:
        return Colors.blueAccent;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'nature':
        return Icons.forest;
      case 'urban':
        return Icons.location_city;
      case 'abstract':
        return Icons.brush;
      case 'space':
        return Icons.rocket_launch;
      case 'sky':
        return Icons.wb_cloudy;
      case 'ocean':
        return Icons.water;
      case 'beach':
        return Icons.beach_access;
      case 'desert':
        return Icons.landscape;
      case 'road':
        return Icons.route;
      case 'art':
        return Icons.palette;
      case 'people':
        return Icons.people;
      case 'minimal':
        return Icons.crop_free;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(category);
    final categoryIcon = _getCategoryIcon(category);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: categoryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                categoryIcon,
                color: categoryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${wallpapers.length} ${wallpapers.length == 1 ? 'Image' : 'Images'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: wallpapers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    categoryIcon,
                    size: 64,
                    color: Colors.white54,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No images in this category',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(AppConstants.gridSpacing),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: AppConstants.gridCrossAxisCount,
                childAspectRatio: AppConstants.gridChildAspectRatio,
                crossAxisSpacing: AppConstants.gridSpacing,
                mainAxisSpacing: AppConstants.gridSpacing,
              ),
              itemCount: wallpapers.length,
              itemBuilder: (context, index) {
                final wallpaper = wallpapers[index];
                return WallpaperGridItem(
                  wallpaper: wallpaper,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FullscreenPreviewScreen(
                          wallpaper: wallpaper,
                          initialIndex: index,
                          wallpapers: wallpapers,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

