import 'package:flutter/material.dart';
import 'dart:async';
import '../models/wallpaper.dart';
import '../services/wallpaper_service.dart';
import '../services/favorites_service.dart';
import 'fullscreen_preview_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Wallpaper> _wallpapers = [];
  List<Wallpaper> _favoriteWallpapers = [];
  bool _isLoading = true;
  int _currentSlideIndex = 0;
  Timer? _slideTimer;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _loadWallpapers();
  }

  Future<void> _loadWallpapers() async {
    setState(() => _isLoading = true);
    final wallpapers = await WallpaperService.loadWallpapers();
    final favoriteIds = await FavoritesService.getFavorites();

    if (mounted) {
      setState(() {
        _wallpapers = wallpapers;
        _favoriteWallpapers = wallpapers
            .where((w) => favoriteIds.contains(w.id))
            .toList();
        _isLoading = false;
      });

      // Start auto-scroll slideshow
      if (_wallpapers.isNotEmpty) {
        _startSlideshow();
      }
    }
  }

  void _startSlideshow() {
    _slideTimer?.cancel();
    _slideTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted && _wallpapers.isNotEmpty) {
        setState(() {
          _currentSlideIndex = (_currentSlideIndex + 1) % _wallpapers.length;
        });
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            _currentSlideIndex,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _slideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWallpapers,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Auto-scrolling Slideshow
                    if (_wallpapers.isNotEmpty) ...[
                      SizedBox(
                        height: 300,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _wallpapers.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentSlideIndex = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            final wallpaper = _wallpapers[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => FullscreenPreviewScreen(
                                      wallpaper: wallpaper,
                                      initialIndex: index,
                                      wallpapers: _wallpapers,
                                    ),
                                  ),
                                ).then((_) {
                                  _loadWallpapers();
                                });
                              },
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: wallpaper.url,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: Colors.grey[900],
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                          color: Colors.grey[900],
                                          child: const Icon(
                                            Icons.error,
                                            color: Colors.white54,
                                          ),
                                        ),
                                  ),
                                  // Gradient overlay for better text visibility
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withOpacity(0.7),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Title overlay
                                  Positioned(
                                    bottom: 20,
                                    left: 20,
                                    right: 20,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          wallpaper.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          wallpaper.category,
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      // Slide indicators
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _wallpapers.length > 10 ? 10 : _wallpapers.length,
                            (index) {
                              // Show indicator for current slide
                              final isActive = _wallpapers.length <= 10
                                  ? _currentSlideIndex == index
                                  : (_currentSlideIndex % _wallpapers.length) ==
                                        index;
                              return Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isActive
                                      ? Colors.blueAccent
                                      : Colors.grey,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Favorites Section
                    if (_favoriteWallpapers.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.favorite,
                              color: Colors.red,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Favorite Images',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _favoriteWallpapers.length,
                          itemBuilder: (context, index) {
                            final wallpaper = _favoriteWallpapers[index];
                            return Container(
                              width: 150,
                              margin: const EdgeInsets.only(right: 12),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => FullscreenPreviewScreen(
                                        wallpaper: wallpaper,
                                        initialIndex: _wallpapers.indexOf(
                                          wallpaper,
                                        ),
                                        wallpapers: _wallpapers,
                                      ),
                                    ),
                                  ).then((_) {
                                    _loadWallpapers();
                                  });
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      CachedNetworkImage(
                                        imageUrl: wallpaper.url,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            Container(
                                              color: Colors.grey[900],
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            ),
                                        errorWidget: (context, url, error) =>
                                            Container(
                                              color: Colors.grey[900],
                                              child: const Icon(
                                                Icons.error,
                                                color: Colors.white54,
                                              ),
                                            ),
                                      ),
                                      // Favorite icon overlay
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(
                                              0.5,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.favorite,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ] else ...[
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.favorite_border,
                                size: 64,
                                color: Colors.white54,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No favorites yet',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
