import '../../domain/entities/update_config.dart';
import 'semantic_version.dart';

enum UpdateStatus { none, softUpdate, forceUpdate }

class UpdateChecker {
  const UpdateChecker();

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
