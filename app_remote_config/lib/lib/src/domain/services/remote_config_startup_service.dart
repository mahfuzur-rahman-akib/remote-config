import '../../core/utils/update_checker.dart';
import '../entities/app_config.dart';
import '../entities/maintenance_config.dart';
import '../entities/update_config.dart';
import '../repositories/remote_config_repository.dart';

enum RemoteConfigStartupStatus { maintenance, forceUpdate, softUpdate, ready }

class RemoteConfigStartupResult {
  final RemoteConfigStartupStatus status;
  final AppConfig config;

  const RemoteConfigStartupResult(this.status, this.config);
}

class RemoteConfigStartupService {
  final RemoteConfigRepository repository;
  final String currentVersion;
  final UpdateChecker _updateChecker;

  const RemoteConfigStartupService({
    required this.repository,
    required this.currentVersion,
    UpdateChecker updateChecker = const UpdateChecker(),
  }) : _updateChecker = updateChecker;

  Future<RemoteConfigStartupResult> checkStatus() async {
    try {
      final config = await repository.fetchConfig();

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
          return RemoteConfigStartupResult(
            RemoteConfigStartupStatus.ready,
            config,
          );
      }
    } catch (_) {
      // Graceful fallback to ready state using cached/default config
      return RemoteConfigStartupResult(
        RemoteConfigStartupStatus.ready,
        repository.config,
      );
    }
  }
}
