import 'package:flutter/material.dart';
import '../models/wallpaper.dart';
import '../services/wallpaper_service.dart';
import '../services/favorites_service.dart';
import '../widgets/wallpaper_grid_item.dart';
import '../utils/constants.dart';
import 'fullscreen_preview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Wallpaper> _wallpapers = [];
  bool _isLoading = true;
  bool _showFavoritesOnly = false;
  List<String> _favoriteIds = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadWallpapers();
    _loadFavorites();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWallpapers() async {
    setState(() => _isLoading = true);
    final wallpapers = await WallpaperService.loadWallpapers();
    if (mounted) {
      setState(() {
        _wallpapers = wallpapers;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFavorites() async {
    final favorites = await FavoritesService.getFavorites();
    if (mounted) {
      setState(() {
        _favoriteIds = favorites;
      });
    }
  }

  List<Wallpaper> get _displayedWallpapers {
    List<Wallpaper> filtered = _wallpapers;

    // Apply favorites filter
    if (_showFavoritesOnly) {
      filtered = filtered.where((w) => _favoriteIds.contains(w.id)).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((wallpaper) {
        return wallpaper.title.toLowerCase().contains(_searchQuery) ||
            wallpaper.category.toLowerCase().contains(_searchQuery) ||
            wallpaper.author.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ScreenSaverWallPro'),
        actions: [
          IconButton(
            icon: Icon(
              _showFavoritesOnly ? Icons.favorite : Icons.favorite_border,
              color: _showFavoritesOnly ? Colors.red : null,
            ),
            onPressed: () {
              setState(() {
                _showFavoritesOnly = !_showFavoritesOnly;
              });
            },
            tooltip: _showFavoritesOnly ? 'Show All' : 'Show Favorites',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search Box
                Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search wallpapers...',
                      hintStyle: TextStyle(color: Colors.white54),
                      prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.white54),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),

                // Results count (if searching)
                if (_searchQuery.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Icon(Icons.search, size: 16, color: Colors.white70),
                        const SizedBox(width: 8),
                        Text(
                          '${_displayedWallpapers.length} ${_displayedWallpapers.length == 1 ? 'result' : 'results'} found',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 8),

                // Wallpapers Grid
                Expanded(
                  child: _displayedWallpapers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _searchQuery.isNotEmpty
                                    ? Icons.search_off
                                    : Icons.favorite_border,
                                size: 64,
                                color: Colors.white54,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.isNotEmpty
                                    ? 'No results found for "$_searchQuery"'
                                    : _showFavoritesOnly
                                    ? 'No favorites yet'
                                    : 'No wallpapers available',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 18,
                                ),
                              ),
                              if (_searchQuery.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    _searchController.clear();
                                  },
                                  child: const Text('Clear search'),
                                ),
                              ],
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadWallpapers,
                          child: GridView.builder(
                            padding: const EdgeInsets.all(
                              AppConstants.gridSpacing,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      AppConstants.gridCrossAxisCount,
                                  childAspectRatio:
                                      AppConstants.gridChildAspectRatio,
                                  crossAxisSpacing: AppConstants.gridSpacing,
                                  mainAxisSpacing: AppConstants.gridSpacing,
                                ),
                            itemCount: _displayedWallpapers.length,
                            itemBuilder: (context, index) {
                              final wallpaper = _displayedWallpapers[index];
                              return WallpaperGridItem(
                                wallpaper: wallpaper,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => FullscreenPreviewScreen(
                                        wallpaper: wallpaper,
                                        initialIndex: _displayedWallpapers
                                            .indexOf(wallpaper),
                                        wallpapers: _displayedWallpapers,
                                      ),
                                    ),
                                  ).then((_) {
                                    // Refresh favorites when returning
                                    _loadFavorites();
                                  });
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
