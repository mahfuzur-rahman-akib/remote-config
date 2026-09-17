import '../../domain/entities/update_config.dart';
import 'semantic_version.dart';

/// The result of an update check.
enum UpdateStatus {
  /// No update is required.
  none,

  /// A new version is available, but not mandatory.
  softUpdate,

  /// A new version is required to continue.
  forceUpdate
}

/// Utility class for checking update status based on version comparison.
class UpdateChecker {
  const UpdateChecker();

  /// Compares the [currentVersion] against the [config] to determine if an update is needed.
  UpdateStatus checkUpdateStatus({
    required String currentVersion,
    required UpdateConfig config,
  }) {
    final current = SemanticVersion.parse(currentVersion);
    final minimum = SemanticVersion.parse(config.minimumSupportedVersion);
    final latest = SemanticVersion.parse(config.latestVersion);

    if (config.forceUpdate) {
      return UpdateStatus.forceUpdate;
    }

    if (current < minimum) {
      return UpdateStatus.forceUpdate;
    }

    if (current < latest) {
      return UpdateStatus.softUpdate;
    }

    return UpdateStatus.none;
  }
}
