import '../entities/app_config.dart';

abstract interface class RemoteConfigRepository {
  /// Fetches the remote configuration from the source.
  Future<AppConfig> fetchConfig();

  /// Returns the current active configuration.
  AppConfig get config;

  /// Returns true if the configuration has been initialized.
  bool get isInitialized;

  /// Refreshes the configuration manually.
  Future<void> refresh();
}
