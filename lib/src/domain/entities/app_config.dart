import 'feature_config.dart';
import 'maintenance_config.dart';
import 'review_config.dart';
import 'update_config.dart';

class AppConfig {
  final MaintenanceConfig maintenance;
  final UpdateConfig update;
  final FeatureConfig features;
  final ReviewConfig review;

  const AppConfig({
    required this.maintenance,
    required this.update,
    required this.features,
    required this.review,
  });

  factory AppConfig.empty() => AppConfig(
        maintenance: MaintenanceConfig.empty(),
        update: UpdateConfig.empty(),
        features: FeatureConfig.empty(),
        review: ReviewConfig.empty(),
      );
}
