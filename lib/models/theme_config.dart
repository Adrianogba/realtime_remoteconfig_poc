import 'package:flutter/material.dart';

/// Model representing the complete theme configuration from Remote Config
/// All fields are at the top level for a simple, flat JSON structure
class ThemeConfig {
  // Content
  final String appBarTitle;
  final String mainText;
  final String fabIconName;

  // App bar background
  final String appBarBackgroundType; // 'color' or 'image'
  final String appBarBackgroundColor;
  final String? appBarBackgroundImage;

  // Theme colors
  final String primaryColor;
  final String secondaryColor;
  final String backgroundColor;
  final String textColor;
  final String appBarTextColor;
  final String fabColor;
  final String fabIconColor;

  ThemeConfig({
    required this.appBarTitle,
    required this.mainText,
    required this.fabIconName,
    required this.appBarBackgroundType,
    required this.appBarBackgroundColor,
    this.appBarBackgroundImage,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.textColor,
    required this.appBarTextColor,
    required this.fabColor,
    required this.fabIconColor,
  });

  factory ThemeConfig.fromJson(Map<String, dynamic> json) {
    return ThemeConfig(
      appBarTitle: json['app_bar_title'] ?? 'Remote Config POC',
      mainText: json['main_text'] ?? 'Welcome to Remote Config!',
      fabIconName: json['fab_icon_name'] ?? 'add',
      appBarBackgroundType: json['app_bar_background_type'] ?? 'color',
      appBarBackgroundColor: json['app_bar_background_color'] ?? '#6200EE',
      appBarBackgroundImage: json['app_bar_background_image'],
      primaryColor: json['primary_color'] ?? '#6200EE',
      secondaryColor: json['secondary_color'] ?? '#03DAC6',
      backgroundColor: json['background_color'] ?? '#FFFFFF',
      textColor: json['text_color'] ?? '#000000',
      appBarTextColor: json['app_bar_text_color'] ?? '#FFFFFF',
      fabColor: json['fab_color'] ?? '#03DAC6',
      fabIconColor: json['fab_icon_color'] ?? '#000000',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'app_bar_title': appBarTitle,
      'main_text': mainText,
      'fab_icon_name': fabIconName,
      'app_bar_background_type': appBarBackgroundType,
      'app_bar_background_color': appBarBackgroundColor,
      if (appBarBackgroundImage != null) 'app_bar_background_image': appBarBackgroundImage,
      'primary_color': primaryColor,
      'secondary_color': secondaryColor,
      'background_color': backgroundColor,
      'text_color': textColor,
      'app_bar_text_color': appBarTextColor,
      'fab_color': fabColor,
      'fab_icon_color': fabIconColor,
    };
  }

  factory ThemeConfig.defaultConfig() {
    return ThemeConfig(
      appBarTitle: 'Remote Config POC',
      mainText: 'Welcome! Configure me remotely.',
      fabIconName: 'add',
      appBarBackgroundType: 'color',
      appBarBackgroundColor: '#6200EE',
      primaryColor: '#6200EE',
      secondaryColor: '#03DAC6',
      backgroundColor: '#FFFFFF',
      textColor: '#000000',
      appBarTextColor: '#FFFFFF',
      fabColor: '#03DAC6',
      fabIconColor: '#000000',
    );
  }

  // FAB icon helper
  IconData getFabIcon() => _iconMap[fabIconName.toLowerCase()] ?? Icons.add;

  // Color helpers
  Color getPrimaryColor() => _parseColor(primaryColor);
  Color getSecondaryColor() => _parseColor(secondaryColor);
  Color getBackgroundColor() => _parseColor(backgroundColor);
  Color getTextColor() => _parseColor(textColor);
  Color getAppBarTextColor() => _parseColor(appBarTextColor);
  Color getAppBarBackgroundColor() => _parseColor(appBarBackgroundColor);
  Color getFabColor() => _parseColor(fabColor);
  Color getFabIconColor() => _parseColor(fabIconColor);

  // App bar background helpers
  bool get isAppBarImage => appBarBackgroundType == 'image' && appBarBackgroundImage != null;

  static Color _parseColor(String hex) {
    try {
      String cleanHex = hex.replaceFirst('#', '');
      if (cleanHex.length == 6) {
        cleanHex = 'FF$cleanHex';
      }
      return Color(int.parse(cleanHex, radix: 16));
    } catch (e) {
      return Colors.grey;
    }
  }

  static final Map<String, IconData> _iconMap = {
    'add': Icons.add,
    'star': Icons.star,
    'favorite': Icons.favorite,
    'home': Icons.home,
    'settings': Icons.settings,
    'person': Icons.person,
    'notifications': Icons.notifications,
    'cloud': Icons.cloud,
    'rocket': Icons.rocket_launch,
    'fire': Icons.local_fire_department,
    'diamond': Icons.diamond,
    'bolt': Icons.bolt,
    'celebration': Icons.celebration,
    'emoji': Icons.emoji_emotions,
    'thumb_up': Icons.thumb_up,
    'check': Icons.check_circle,
    'edit': Icons.edit,
    'delete': Icons.delete,
    'share': Icons.share,
    'send': Icons.send,
    'refresh': Icons.refresh,
  };

  static List<String> get availableIcons => _iconMap.keys.toList();
}

/// Example JSON structure for Remote Config:
/// ```json
/// {
///   "app_bar_title": "My Custom App",
///   "main_text": "Hello from Remote Config!",
///   "fab_icon_name": "add",
///   "app_bar_background_type": "color",
///   "app_bar_background_color": "#6200EE",
///   "app_bar_background_image": "https://example.com/header.jpg",
///   "primary_color": "#6200EE",
///   "secondary_color": "#03DAC6",
///   "background_color": "#FFFFFF",
///   "text_color": "#000000",
///   "app_bar_text_color": "#FFFFFF",
///   "fab_color": "#03DAC6",
///   "fab_icon_color": "#000000"
/// }
/// ```
///
/// Available FAB icons: add, star, favorite, home, settings, person, notifications,
/// cloud, rocket, fire, diamond, bolt, celebration, emoji, thumb_up, check,
/// edit, delete, share, send, refresh
