import 'package:flutter/widgets.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/datasources/firebase_remote_config_datasource.dart';
import 'data/datasources/review_local_datasource.dart';
import 'data/repositories/remote_config_repository_impl.dart';
import 'data/repositories/review_repository_impl.dart';
import 'domain/entities/app_config.dart';
import 'domain/logic/review_decision_engine.dart';
import 'domain/services/remote_config_startup_service.dart';
import 'logic/remote_config_orchestrator.dart';
import 'logic/review_controller.dart';
import 'presentation/widgets/review_prompt_dialog.dart';

/// The main entry point for the App Remote Config package.
///
/// This facade class orchestrates initialization, configuration retrieval,
/// and review flow management.
class AppRemoteConfig {
  AppRemoteConfig._();

  /// The singleton instance of [AppRemoteConfig].
  static final AppRemoteConfig instance = AppRemoteConfig._();

  RemoteConfigOrchestrator? _orchestrator;
  ReviewController? _reviewController;

  bool _enableUpdateDialog = true;
  bool _enableInAppReview = true;

  /// Returns true if the package has been successfully initialized.
  bool get isInitialized => _orchestrator != null;

  /// Initializes the Remote Config services.
  ///
  /// This must be called once at app startup, typically after Firebase is initialized.
  ///
  /// [minimumFetchInterval] defines the minimum time between fetches.
  /// [fetchTimeout] defines the timeout for fetching configuration.
  ///
  /// Selective initialization flags:
  /// [enableUpdateDialog] if false, maintenance and update checks will be ignored.
  /// [enableInAppReview] if false, the in-app review controller will not be initialized.
  Future<void> initialize({
    Duration minimumFetchInterval = const Duration(hours: 1),
    Duration fetchTimeout = const Duration(seconds: 10),
    bool enableUpdateDialog = true,
    bool enableInAppReview = true,
  }) async {
    if (_orchestrator != null) return;

    _enableUpdateDialog = enableUpdateDialog;
    _enableInAppReview = enableInAppReview;

    final dataSource = FirebaseRemoteConfigDataSource(
      FirebaseRemoteConfig.instance,
      minimumFetchInterval: minimumFetchInterval,
      fetchTimeout: fetchTimeout,
    );
    await dataSource.initialize();
    
    final repository = RemoteConfigRepositoryImpl(dataSource);
    _orchestrator = RemoteConfigOrchestrator(
      repository,
      dataSource: dataSource,
      enableUpdateDialog: _enableUpdateDialog,
    );
    await _orchestrator!.init();

    if (_enableInAppReview) {
      final prefs = await SharedPreferences.getInstance();
      final reviewRepo = ReviewRepositoryImpl(ReviewLocalDataSource(prefs));
      _reviewController = ReviewController(
        reviewRepository: reviewRepo,
        decisionEngine: const ReviewDecisionEngine(),
        getReviewConfig: () => getConfig().review,
      );
    }
  }

  /// Returns the current [AppConfig].
  ///
  /// Throws a [StateError] if [initialize] has not been called.
  AppConfig getConfig() => _requireOrchestrator().repository.config;

  /// Returns a [Stream] of [AppConfig] that emits every time the configuration changes.
  Stream<AppConfig> watchConfig() => _requireOrchestrator().watchConfig();

  /// Refreshes the configuration from the remote server.
  Future<AppConfig> refresh() => _requireOrchestrator().refresh();

  /// Checks the startup status based on the current version.
  ///
  /// Useful for mandatory updates and maintenance mode checks.
  Future<RemoteConfigStartupResult> checkStartup(String currentVersion) =>
      _requireOrchestrator().checkStartup(currentVersion);

  /// Convenience method to get a feature flag.
  bool getFlag(String key, {bool defaultValue = false}) {
    return getConfig().features.flags[key] ?? defaultValue;
  }

  /// Records a successful user session event and evaluates if a review prompt should be shown.
  ///
  /// [context] is required to show the review prompt dialog.
  /// Returns `true` if a dialog was shown, `false` otherwise.
  Future<bool> recordGoodSession(BuildContext context) async {
    if (!_enableInAppReview) return false;
    _requireOrchestrator();
    final controller = _reviewController;
    if (controller == null) return false;

    final shouldShow = await controller.recordGoodSessionAndEvaluate();
    if (!shouldShow || !context.mounted) return false;

    final choice = await showReviewPromptDialog(context);
    await controller.handleUserChoice(choice);
    return true;
  }

  /// Disposes of internal resources.
  void dispose() {
    _orchestrator?.dispose();
    _orchestrator = null;
    _reviewController = null;
  }

  RemoteConfigOrchestrator _requireOrchestrator() {
    final orchestrator = _orchestrator;
    if (orchestrator == null) {
      throw StateError('AppRemoteConfig not initialized. Call initialize() first.');
    }
    return orchestrator;
  }

  /// Injects a [RemoteConfigOrchestrator] for testing purposes.
  @visibleForTesting
  void debugInjectOrchestrator(RemoteConfigOrchestrator orchestrator) => 
      _orchestrator = orchestrator;

  /// Injects a [ReviewController] for testing purposes.
  @visibleForTesting
  void debugInjectReviewController(ReviewController controller) =>
      _reviewController = controller;
}
