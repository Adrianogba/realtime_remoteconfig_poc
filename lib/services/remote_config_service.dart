import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import '../models/theme_config.dart';

/// Service to handle Firebase Remote Config with realtime updates
class RemoteConfigService {
  static final RemoteConfigService _instance = RemoteConfigService._internal();
  factory RemoteConfigService() => _instance;
  RemoteConfigService._internal();

  /// Firebase Remote Config instance
  late final FirebaseRemoteConfig _remoteConfig;
  
  /// Stream controller for real-time theme updates
  final _themeConfigController = StreamController<ThemeConfig>.broadcast();
  
  /// Stream of theme configuration updates
  Stream<ThemeConfig> get themeConfigStream => _themeConfigController.stream;

  /// Current theme configuration
  ThemeConfig _currentConfig = ThemeConfig.defaultConfig();
  ThemeConfig get currentConfig => _currentConfig;

  /// Subscription to realtime config updates
  StreamSubscription<RemoteConfigUpdate>? _realtimeSubscription;
  
  /// Timer for polling fallback
  Timer? _pollingTimer;
  
  /// Polling interval (should match or exceed minimumFetchInterval)
  static const _pollingInterval = Duration(seconds: 10);

  /// The key used in Firebase Remote Config for the theme JSON
  static const String _themeConfigKey = 'theme_config';

  /// Initialize the service with Firebase Remote Config
  Future<void> initialize() async {
    _remoteConfig = FirebaseRemoteConfig.instance;
    
    // Configure Remote Config settings
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(minutes: 1),
      minimumFetchInterval: const Duration(seconds: 10), // Match polling interval
    ));

    // Set default values
    await _remoteConfig.setDefaults({
      _themeConfigKey: jsonEncode(ThemeConfig.defaultConfig().toJson()),
    });

    // Initial fetch
    await _fetchAndActivate();
    
    // Set up realtime listener
    _setupRealtimeListener();
    
    if (kDebugMode) {
      print('RemoteConfigService: Initialized');
    }
  }

  /// Fetch and activate remote config values
  Future<void> _fetchAndActivate() async {
    try {
      // Fetch latest values from Firebase
      final updated = await _remoteConfig.fetchAndActivate();
      
      if (updated) {
        // Only apply if there were actual changes
        _applyConfig();
        if (kDebugMode) {
          print('RemoteConfigService: New config fetched and applied');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('RemoteConfigService: Fetch error - $e');
      }
    }
  }

  /// Apply the current remote config values
  void _applyConfig() {
    try {
      final jsonString = _remoteConfig.getString(_themeConfigKey);
      
      if (jsonString.isNotEmpty) {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        final newConfig = ThemeConfig.fromJson(json);
        
        // Only update if config actually changed
        if (_hasConfigChanged(newConfig)) {
          _currentConfig = newConfig;
          _themeConfigController.add(_currentConfig);
          
          if (kDebugMode) {
            print('RemoteConfigService: Config updated:');
            print('  Title: ${_currentConfig.appBarTitle}');
            print('  Text: ${_currentConfig.mainText}');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('RemoteConfigService: Parse error - $e');
      }
    }
  }
  
  /// Check if config has changed
  bool _hasConfigChanged(ThemeConfig newConfig) {
    return newConfig.appBarTitle != _currentConfig.appBarTitle ||
           newConfig.mainText != _currentConfig.mainText ||
           newConfig.fabIconName != _currentConfig.fabIconName ||
           newConfig.appBarBackgroundType != _currentConfig.appBarBackgroundType ||
           newConfig.appBarBackgroundColor != _currentConfig.appBarBackgroundColor ||
           newConfig.backgroundColor != _currentConfig.backgroundColor ||
           newConfig.fabColor != _currentConfig.fabColor;
  }

  /// Set up real-time listener for config updates
  void _setupRealtimeListener() {
    _realtimeSubscription?.cancel();
    _pollingTimer?.cancel();
    
    // Listen for realtime config updates from Firebase
    _realtimeSubscription = _remoteConfig.onConfigUpdated.listen(
      (RemoteConfigUpdate event) async {
        if (kDebugMode) {
          print('RemoteConfigService: Realtime update received!');
        }
        
        await _remoteConfig.activate();
        
        if (event.updatedKeys.contains(_themeConfigKey)) {
          _applyConfig();
        }
      },
      onError: (error) {
        if (kDebugMode) {
          print('RemoteConfigService: Realtime error, using polling');
        }
        _startPolling();
      },
    );
    
    // Start polling as backup
    _startPolling();
    
    if (kDebugMode) {
      print('RemoteConfigService: Listeners active');
    }
  }

  /// Start polling as fallback
  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(_pollingInterval, (timer) async {
      await _fetchAndActivate();
    });
  }

  /// Force refresh configuration
  Future<void> refreshConfig() async {
    await _fetchAndActivate();
  }

  /// Dispose the service
  void dispose() {
    _realtimeSubscription?.cancel();
    _pollingTimer?.cancel();
    _themeConfigController.close();
  }
}
