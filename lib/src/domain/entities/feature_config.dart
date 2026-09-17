class FeatureConfig {
  final Map<String, bool> flags;

  const FeatureConfig({
    required this.flags,
  });

  factory FeatureConfig.empty() => const FeatureConfig(flags: {});
}
