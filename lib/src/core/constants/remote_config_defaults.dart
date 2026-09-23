import 'remote_config_keys.dart';

abstract final class RemoteConfigDefaults {
  static Map<String, dynamic> get defaults => {
        RemoteConfigKeys.maintenanceEnabled: false,
        RemoteConfigKeys.maintenanceTitle: 'Under Maintenance',
        RemoteConfigKeys.maintenanceMessage:
            'We are currently performing maintenance. Please try again later.',
        RemoteConfigKeys.forceUpdate: false,
        RemoteConfigKeys.minimumSupportedVersion: '1.0.0',
        RemoteConfigKeys.latestVersion: '1.0.0',
        RemoteConfigKeys.updateTitle: 'Update Required',
        RemoteConfigKeys.updateMessage: 'A newer version of the app is available.',
        RemoteConfigKeys.updateUrlAndroid: '',
        RemoteConfigKeys.updateUrlIos: '',

        RemoteConfigKeys.reviewEnabled: false,
        RemoteConfigKeys.reviewMinGoodSessions: 3,
        RemoteConfigKeys.reviewMaxBadSessions: 2,
        RemoteConfigKeys.reviewCooldownDays: 0,
      };
}
