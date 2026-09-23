import '../../core/utils/update_checker.dart';
import '../entities/app_config.dart';
import '../repositories/remote_config_repository.dart';

/// The status of the application at startup based on the remote configuration.
enum RemoteConfigStartupStatus {
  /// The application is under maintenance and access should be blocked.
  maintenance,

  /// A mandatory update is required to continue using the application.
  forceUpdate,

  /// A new version is available, but the user can choose to continue on the current one.
  softUpdate,

  /// The application is ready to be used.
  ready
}

/// The result of a startup check, containing the status and the configuration used.
class RemoteConfigStartupResult {
  /// The startup status.
  final RemoteConfigStartupStatus status;

  /// The application configuration.
  final AppConfig config;

  const RemoteConfigStartupResult(this.status, this.config);
}

/// Service that evaluates the operational status of the application during startup.
class RemoteConfigStartupService {
  final RemoteConfigRepository repository;
  final String currentVersion;
  final UpdateChecker _updateChecker;
  final bool enableUpdateDialog;

  const RemoteConfigStartupService({
    required this.repository,
    required this.currentVersion,
    UpdateChecker updateChecker = const UpdateChecker(),
    this.enableUpdateDialog = true,
  }) : _updateChecker = updateChecker;

  /// Evaluates the startup status by checking maintenance mode and update requirements.
  Future<RemoteConfigStartupResult> checkStatus() async {
    try {
      final config = await repository.fetchConfig();

      if (!enableUpdateDialog) {
        return RemoteConfigStartupResult(
          RemoteConfigStartupStatus.ready,
          config,
        );
      }

      if (config.maintenance.enabled) {
        return RemoteConfigStartupResult(
          RemoteConfigStartupStatus.maintenance,
          config,
        );
      }

      final updateStatus = _updateChecker.checkUpdateStatus(
        currentVersion: currentVersion,
        config: config.update,
      );

      switch (updateStatus) {
        case UpdateStatus.forceUpdate:
          return RemoteConfigStartupResult(
            RemoteConfigStartupStatus.forceUpdate,
            config,
          );
        case UpdateStatus.softUpdate:
          return RemoteConfigStartupResult(
            RemoteConfigStartupStatus.softUpdate,
            config,
          );
        case UpdateStatus.none:
          break;
      }

      return RemoteConfigStartupResult(
        RemoteConfigStartupStatus.ready,
        config,
      );
    } catch (_) {
      // Graceful fallback to ready state using cached/default config
      return RemoteConfigStartupResult(
        RemoteConfigStartupStatus.ready,
        repository.config,
      );
    }
  }
}
