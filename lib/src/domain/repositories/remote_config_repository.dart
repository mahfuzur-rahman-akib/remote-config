import '../entities/app_config.dart';

/// Abstract interface for the remote configuration repository.
abstract interface class RemoteConfigRepository {
  /// Fetches the remote configuration from the source.
  Future<AppConfig> fetchConfig();

  /// Returns the current active configuration.
  AppConfig get config;

  /// Returns true if the configuration repository has been initialized.
  bool get isInitialized;

  /// Refreshes the configuration manually from the remote source.
  Future<void> refresh();
}
