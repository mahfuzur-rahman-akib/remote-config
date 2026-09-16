import 'package:flutter/foundation.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'core/remote_config_core.dart';
import 'data/datasources/firebase_remote_config_datasource.dart';
import 'data/repositories/remote_config_repository_impl.dart';
import 'domain/entities/app_config.dart';
import 'domain/services/remote_config_startup_service.dart';

/// Single public entry point. No DI framework required.
///
/// ```dart
/// await AppRemoteConfig.instance.initialize();
/// final config = AppRemoteConfig.instance.getConfig();
/// AppRemoteConfig.instance.watchConfig().listen((c) { ... });
/// ```
class AppRemoteConfig {
  AppRemoteConfig._();
  static final AppRemoteConfig instance = AppRemoteConfig._();

  RemoteConfigCore? _core;
  bool get isInitialized => _core != null;

  /// Call once, after `Firebase.initializeApp()`, before `runApp()`.
  /// Safe to call multiple times — later calls are no-ops.
  Future<void> initialize({
    Duration minimumFetchInterval = const Duration(seconds: 15),
    Duration fetchTimeout = const Duration(seconds: 10),
  }) async {
    if (_core != null) return;
    final dataSource = FirebaseRemoteConfigDataSource(
      FirebaseRemoteConfig.instance,
      minimumFetchInterval: minimumFetchInterval,
      fetchTimeout: fetchTimeout,
    );
    await dataSource.initialize();
    final repository = RemoteConfigRepositoryImpl(dataSource);
    _core = RemoteConfigCore(repository, dataSource: dataSource);
    await _core!.init();
  }

  /// Synchronous cached snapshot. Never throws.
  AppConfig getConfig() => _requireCore().repository.config;

  /// Emits current config immediately, then on every refresh() and every
  /// realtime push Firebase sends via onConfigUpdated.
  Stream<AppConfig> watchConfig() => _requireCore().watchConfig();

  /// Manual re-fetch (pull-to-refresh, retry button, etc).
  Future<AppConfig> refresh() => _requireCore().refresh();

  Future<RemoteConfigStartupResult> checkStartup(String currentVersion) =>
      _requireCore().checkStartup(currentVersion);

  /// Call from your app's dispose/teardown if you need to stop the
  /// realtime listener explicitly (rarely needed — app lifetime singleton).
  void dispose() {
    _core?.dispose();
    _core = null;
  }

  RemoteConfigCore _requireCore() {
    final core = _core;
    if (core == null) {
      throw StateError(
          'AppRemoteConfig not initialized. Call initialize() first.');
    }
    return core;
  }

  @visibleForTesting
  void debugInjectCore(RemoteConfigCore core) => _core = core;
}
