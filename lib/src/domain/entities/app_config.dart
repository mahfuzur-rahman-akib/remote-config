import 'maintenance_config.dart';
import 'update_config.dart';

class AppConfig {
  final MaintenanceConfig maintenance;
  final UpdateConfig update;

  const AppConfig({
    required this.maintenance,
    required this.update,
  });

  factory AppConfig.empty() => AppConfig(
        maintenance: MaintenanceConfig.empty(),
        update: UpdateConfig.empty(),
      );
}
