class UpdateConfig {
  final bool forceUpdate;
  final String minimumSupportedVersion;
  final String latestVersion;
  final String title;
  final String message;
  final String androidUrl;
  final String iosUrl;

  const UpdateConfig({
    required this.forceUpdate,
    required this.minimumSupportedVersion,
    required this.latestVersion,
    required this.title,
    required this.message,
    required this.androidUrl,
    required this.iosUrl,
  });

  factory UpdateConfig.empty() => const UpdateConfig(
        forceUpdate: false,
        minimumSupportedVersion: '0.0.0',
        latestVersion: '0.0.0',
        title: '',
        message: '',
        androidUrl: '',
        iosUrl: '',
      );
}
