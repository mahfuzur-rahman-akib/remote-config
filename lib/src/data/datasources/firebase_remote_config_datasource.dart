import 'dart:async';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import '../../core/constants/remote_config_defaults.dart';
import '../../core/exceptions/remote_config_exception.dart';

class FirebaseRemoteConfigDataSource {
  final FirebaseRemoteConfig _remoteConfig;
  final Duration minimumFetchInterval;
  final Duration fetchTimeout;

  FirebaseRemoteConfigDataSource(
    this._remoteConfig, {
    this.minimumFetchInterval = const Duration(hours: 1),
    this.fetchTimeout = const Duration(seconds: 10),
  });

  Future<void> initialize() async {
    try {
      await _remoteConfig.setDefaults(RemoteConfigDefaults.defaults);
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: fetchTimeout,
          minimumFetchInterval: minimumFetchInterval,
        ),
      );
    } catch (e) {
      throw RemoteConfigInitializationException(e.toString());
    }
  }

  Future<bool> fetchAndActivate() async {
    try {
      return await _remoteConfig.fetchAndActivate();
    } catch (e) {
      throw RemoteConfigFetchException(e.toString());
    }
  }

  /// Fires when Firebase signals new values are available server-side.
  Stream<RemoteConfigUpdate> get onConfigUpdated => _remoteConfig.onConfigUpdated;

  /// Activates values already pushed via [onConfigUpdated] — local only,
  /// no network round trip (Firebase already delivered the payload).
  Future<void> activateUpdatedConfig() => _remoteConfig.activate();

  bool getBool(String key) => _remoteConfig.getBool(key);
  String getString(String key) => _remoteConfig.getString(key);
  int getInt(String key) => _remoteConfig.getInt(key);
  double getDouble(String key) => _remoteConfig.getDouble(key);

  Map<String, bool> getAllFlags() {
    final all = _remoteConfig.getAll();
    return all.map((key, value) => MapEntry(key, value.asBool()));
  }
}
