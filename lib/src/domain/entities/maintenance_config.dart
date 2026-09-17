class MaintenanceConfig {
  final bool enabled;
  final String title;
  final String message;

  const MaintenanceConfig({
    required this.enabled,
    required this.title,
    required this.message,
  });

  factory MaintenanceConfig.empty() => const MaintenanceConfig(
        enabled: false,
        title: '',
        message: '',
      );
}
