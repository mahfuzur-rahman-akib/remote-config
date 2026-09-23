class ReviewConfig {
  final bool enabled;
  final int minGoodSessions;
  final int maxBadSessions;
  final int cooldownDays;

  const ReviewConfig({
    required this.enabled,
    required this.minGoodSessions,
    required this.maxBadSessions,
    required this.cooldownDays,
  });

  factory ReviewConfig.empty() => const ReviewConfig(
        enabled: false,
        minGoodSessions: 999999,
        maxBadSessions: 0,
        cooldownDays: 0,
      );
}
