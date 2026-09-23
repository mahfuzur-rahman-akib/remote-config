import '../../core/constants/remote_config_keys.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/entities/feature_config.dart';
import '../../domain/entities/maintenance_config.dart';
import '../../domain/entities/review_config.dart';
import '../../domain/entities/update_config.dart';
import '../datasources/firebase_remote_config_datasource.dart';

class AppConfigModel extends AppConfig {
  const AppConfigModel({
    required super.maintenance,
    required super.update,
    required super.features,
    required super.review,
  });

  factory AppConfigModel.fromDataSource(FirebaseRemoteConfigDataSource dataSource) {
    return AppConfigModel(
      maintenance: MaintenanceConfig(
        enabled: dataSource.getBool(RemoteConfigKeys.maintenanceEnabled),
        title: dataSource.getString(RemoteConfigKeys.maintenanceTitle),
        message: dataSource.getString(RemoteConfigKeys.maintenanceMessage),
      ),
      update: UpdateConfig(
        forceUpdate: dataSource.getBool(RemoteConfigKeys.forceUpdate),
        minimumSupportedVersion:
            dataSource.getString(RemoteConfigKeys.minimumSupportedVersion),
        latestVersion: dataSource.getString(RemoteConfigKeys.latestVersion),
        title: dataSource.getString(RemoteConfigKeys.updateTitle),
        message: dataSource.getString(RemoteConfigKeys.updateMessage),
        androidUrl: dataSource.getString(RemoteConfigKeys.updateUrlAndroid),
        iosUrl: dataSource.getString(RemoteConfigKeys.updateUrlIos),
      ),
      features: FeatureConfig(
        flags: dataSource.getAllFlags(),
      ),
      review: ReviewConfig(
        enabled: dataSource.getBool(RemoteConfigKeys.reviewEnabled),
        minGoodSessions: dataSource.getInt(RemoteConfigKeys.reviewMinGoodSessions),
        maxBadSessions: dataSource.getInt(RemoteConfigKeys.reviewMaxBadSessions),
        cooldownDays: dataSource.getInt(RemoteConfigKeys.reviewCooldownDays),
      ),
    );
  }
}
