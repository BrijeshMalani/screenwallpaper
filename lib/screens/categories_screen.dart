import 'package:flutter/material.dart';
import '../models/wallpaper.dart';
import '../services/wallpaper_service.dart';
import 'category_detail_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _isLoading = true;
  Map<String, List<Wallpaper>> _categoriesMap = {};
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadWallpapers();
  }

  Future<void> _loadWallpapers() async {
    setState(() => _isLoading = true);
    try {
      final wallpapers = await WallpaperService.loadWallpapers();

      // Group wallpapers by category
      final Map<String, List<Wallpaper>> categoriesMap = {};
      for (var wallpaper in wallpapers) {
        if (!categoriesMap.containsKey(wallpaper.category)) {
          categoriesMap[wallpaper.category] = [];
        }
        categoriesMap[wallpaper.category]!.add(wallpaper);
      }

      if (mounted) {
        setState(() {
          _categoriesMap = categoriesMap;
          _categories = categoriesMap.keys.toList()..sort();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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

  String? _getCategoryThumbnail(String category) {
    final wallpapers = _categoriesMap[category];
    if (wallpapers != null && wallpapers.isNotEmpty) {
      return wallpapers[0].url;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWallpapers,
              child: _categories.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.category_outlined,
                            size: 64,
                            color: Colors.white54,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No categories available',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.85,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final wallpapers = _categoriesMap[category] ?? [];
                        final count = wallpapers.length;
                        final color = _getCategoryColor(category);
                        final icon = _getCategoryIcon(category);
                        final thumbnail = _getCategoryThumbnail(category);

                        return _buildCategoryCard(
                          category: category,
                          count: count,
                          color: color,
                          icon: icon,
                          thumbnail: thumbnail,
                        );
                      },
                    ),
            ),
    );
  }

  Widget _buildCategoryCard({
    required String category,
    required int count,
    required Color color,
    required IconData icon,
    String? thumbnail,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryDetailScreen(
              category: category,
              wallpapers: _categoriesMap[category] ?? [],
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              if (thumbnail != null)
                CachedNetworkImage(
                  imageUrl: thumbnail,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: color.withOpacity(0.3),
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: color.withOpacity(0.3),
                    child: Icon(icon, size: 60, color: Colors.white70),
                  ),
                )
              else
                Container(
                  color: color.withOpacity(0.3),
                  child: Icon(icon, size: 60, color: Colors.white70),
                ),

              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                      Colors.black.withOpacity(0.9),
                    ],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 28),
                    ),
                    const SizedBox(height: 12),

                    // Category Name
                    Text(
                      category,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Count
                    Row(
                      children: [
                        Icon(Icons.image, size: 16, color: Colors.white70),
                        const SizedBox(width: 4),
                        Text(
                          '$count ${count == 1 ? 'Image' : 'Images'}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Shine effect on tap
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryDetailScreen(
                            category: category,
                            wallpapers: _categoriesMap[category] ?? [],
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
