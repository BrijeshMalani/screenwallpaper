import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'dart:io' show Platform;
import 'webview_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isClearingCache = false;

  Future<void> _clearCache() async {
    setState(() => _isClearingCache = true);
    try {
      await DefaultCacheManager().emptyCache();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cache cleared successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error clearing cache: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isClearingCache = false);
      }
    }
  }

  Future<void> _openPrivacyPolicy() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WebViewScreen(
          url: 'https://www.privacypolicygenerator.info/live.php?token=demo',
          title: 'Privacy Policy',
        ),
      ),
    );
  }

  Future<void> _openTermsOfService() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WebViewScreen(
          url: 'https://www.termsofservicegenerator.net/live.php?token=demo',
          title: 'Terms of Service',
        ),
      ),
    );
  }

  Future<void> _shareApp() async {
    try {
      const shareText =
          'Check out ScreenSaverWallPro - Beautiful wallpapers and screensavers app! Download now and personalize your device.';

      // Share with subject and text - this opens native share dialog with social media options
      await Share.share(
        shareText,
        subject: 'ScreenSaverWallPro - Beautiful Wallpapers App',
      );
    } catch (e) {
      if (mounted) {
        // Fallback: Copy to clipboard if share fails
        try {
          await Clipboard.setData(
            const ClipboardData(
              text:
                  'Check out ScreenSaverWallPro - Beautiful wallpapers and screensavers app! Download now and personalize your device.',
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Share text copied to clipboard. You can paste it anywhere.',
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        } catch (clipboardError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error: $e. Please restart the app to enable sharing feature.',
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  Future<void> _rateApp() async {
    try {
      String url = '';
      if (Platform.isAndroid) {
        // Direct Play Store rating page URL - opens rating/review section directly
        url =
            'https://play.google.com/store/apps/details?id=com.screensaver.screensaverwallpro&showAllReviews=true';

        // First try market:// (opens Play Store app directly to rating page)
        try {
          final marketUri = Uri.parse(
            'market://details?id=com.screensaver.screensaverwallpro',
          );
          await launchUrl(marketUri, mode: LaunchMode.externalApplication);
          return; // Success, exit function
        } catch (marketError) {
          // If market:// fails, fall through to web URL
        }
      } else if (Platform.isIOS) {
        // Replace with your actual App Store ID for rating page
        url = 'https://apps.apple.com/app/id123456789?action=write-review';
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Platform not supported'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Launch web URL (Play Store/App Store in browser)
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open app store. Error: $e\nPlease check your internet connection and try again.',
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFF1E1E1E),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.blueAccent, Colors.purpleAccent],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blueAccent.withOpacity(0.4),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.wallpaper,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ScreenSaverWallPro',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Version 1.0.0',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 20),
              const Text(
                'Beautiful wallpaper and screensaver app with auto-change features.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white60,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'OK',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
    Widget? trailing,
    String? subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(color: Colors.white60, fontSize: 12),
              )
            : null,
        trailing: trailing ?? Icon(Icons.chevron_right, color: Colors.white54),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // General Section
          _buildSectionHeader('GENERAL'),
          _buildSettingsCard(
            title: 'Share App',
            icon: Icons.share,
            iconColor: Colors.greenAccent,
            subtitle: 'Share with friends and family',
            onTap: _shareApp,
          ),
          _buildSettingsCard(
            title: 'Rate Us',
            icon: Icons.star,
            iconColor: Colors.orangeAccent,
            subtitle: 'Love the app? Rate us on the store',
            onTap: _rateApp,
          ),
          _buildSettingsCard(
            title: 'Clear Cache',
            icon: Icons.delete_outline,
            iconColor: Colors.redAccent,
            subtitle: 'Free up storage space',
            onTap: _isClearingCache
                ? () {} // Do nothing when clearing
                : () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: const Text(
                          'Clear Cache',
                          style: TextStyle(color: Colors.white),
                        ),
                        content: const Text(
                          'Are you sure you want to clear all cached images? This will free up storage space but images will need to be downloaded again.',
                          style: TextStyle(color: Colors.white70),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _clearCache();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                            ),
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                    );
                  },
            trailing: _isClearingCache
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.redAccent,
                      ),
                    ),
                  )
                : null,
          ),

          // Legal Section
          _buildSectionHeader('LEGAL'),
          _buildSettingsCard(
            title: 'Privacy Policy',
            icon: Icons.privacy_tip,
            iconColor: Colors.blue,
            subtitle: 'Read our privacy policy',
            onTap: _openPrivacyPolicy,
          ),
          _buildSettingsCard(
            title: 'Terms of Service',
            icon: Icons.description,
            iconColor: Colors.purpleAccent,
            subtitle: 'Read our terms of service',
            onTap: _openTermsOfService,
          ),

          // About Section
          _buildSectionHeader('ABOUT'),
          _buildSettingsCard(
            title: 'About',
            icon: Icons.info_outline,
            iconColor: Colors.cyanAccent,
            subtitle: 'ScreenSaverWallPro v1.0.0',
            onTap: _showAboutDialog,
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
