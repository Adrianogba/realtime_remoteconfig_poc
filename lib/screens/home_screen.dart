import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/theme_config.dart';
import '../services/remote_config_service.dart';

/// Main screen that displays content configured from Remote Config
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RemoteConfigService _remoteConfigService = RemoteConfigService();
  ThemeConfig _themeConfig = ThemeConfig.defaultConfig();

  @override
  void initState() {
    super.initState();
    _initializeRemoteConfig();
  }

  Future<void> _initializeRemoteConfig() async {
    await _remoteConfigService.initialize();
    
    // Listen for real-time updates
    _remoteConfigService.themeConfigStream.listen((config) {
      if (mounted) {
        setState(() {
          _themeConfig = config;
        });
      }
    });
    
    // Set initial config
    setState(() {
      _themeConfig = _remoteConfigService.currentConfig;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _themeConfig.getBackgroundColor(),
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Does nothing - just demonstrates theme color changes
        },
        backgroundColor: _themeConfig.getFabColor(),
        child: Icon(
          _themeConfig.getFabIcon(),
          color: _themeConfig.getFabIconColor(),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final appBarColor = _themeConfig.getAppBarBackgroundColor();
    
    if (_themeConfig.isAppBarImage && _themeConfig.appBarBackgroundImage != null) {
      // App bar with image background (shows color while loading)
      return PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          color: appBarColor, // Show color while image loads
          child: CachedNetworkImage(
            imageUrl: _themeConfig.appBarBackgroundImage!,
            imageBuilder: (context, imageProvider) => Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.cover,
                ),
              ),
              child: _buildAppBarContent(transparent: true),
            ),
            placeholder: (context, url) => _buildAppBarContent(transparent: false),
            errorWidget: (context, url, error) => _buildAppBarContent(transparent: false),
          ),
        ),
      );
    } else {
      // App bar with solid color background
      return AppBar(
        title: Text(
          _themeConfig.appBarTitle,
          style: TextStyle(
            color: _themeConfig.getAppBarTextColor(),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: appBarColor,
        elevation: 2,
      );
    }
  }

  Widget _buildAppBarContent({required bool transparent}) {
    return AppBar(
      title: Text(
        _themeConfig.appBarTitle,
        style: TextStyle(
          color: _themeConfig.getAppBarTextColor(),
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: transparent ? Colors.transparent : _themeConfig.getAppBarBackgroundColor(),
      elevation: transparent ? 0 : 2,
    );
  }

  Widget _buildBody() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Text(
          _themeConfig.mainText,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: _themeConfig.getTextColor(),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
