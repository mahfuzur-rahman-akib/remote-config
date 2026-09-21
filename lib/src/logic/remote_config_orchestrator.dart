import 'dart:async';
import '../data/datasources/firebase_remote_config_datasource.dart';
import '../domain/entities/app_config.dart';
import '../domain/repositories/remote_config_repository.dart';
import '../domain/services/remote_config_startup_service.dart';
import '../core/utils/update_checker.dart';

/// Internal orchestrator that coordinates between data repositories, 
/// realtime listeners, and the public facade.
///
/// This class is not part of the public API and should not be used directly
/// by consumers.
class RemoteConfigOrchestrator {
  final RemoteConfigRepository repository;
  final FirebaseRemoteConfigDataSource? _dataSource;
  final bool enableUpdateDialog;
  final _controller = StreamController<AppConfig>.broadcast();
  StreamSubscription? _rcUpdateSub;

  RemoteConfigOrchestrator(
    this.repository, {
    FirebaseRemoteConfigDataSource? dataSource,
    this.enableUpdateDialog = true,
  }) : _dataSource = dataSource;

  /// Initializes the orchestrator and starts listening for realtime updates.
  Future<AppConfig> init() async {
    final config = await repository.fetchConfig();
    if (!_controller.isClosed) _controller.add(config);
    _listenForRealtimeUpdates();
    return config;
  }

  void _listenForRealtimeUpdates() {
    final ds = _dataSource;
    if (ds == null) return;
    
    _rcUpdateSub = ds.onConfigUpdated.listen(
      (update) async {
        try {
          await ds.activateUpdatedConfig();
          final config = await repository.fetchConfig();
          if (!_controller.isClosed) _controller.add(config);
        } catch (_) {
          // Real-time update failure should not be fatal.
        }
      },
      onError: (error) {
        _rcUpdateSub?.cancel();
        Future.delayed(const Duration(seconds: 5), () {
          _listenForRealtimeUpdates();
        });
      },
      cancelOnError: true,
    );
  }

  /// Manually refreshes the configuration.
  Future<AppConfig> refresh() async {
    final config = await repository.fetchConfig();
    if (!_controller.isClosed) _controller.add(config);
    return config;
  }

  /// Returns a stream of configuration updates.
  Stream<AppConfig> watchConfig() async* {
    yield repository.config;
    yield* _controller.stream;
  }

  /// Evaluates the startup status based on the current configuration and version.
  Future<RemoteConfigStartupResult> checkStartup(String currentVersion) {
    final service = RemoteConfigStartupService(
      repository: repository,
      currentVersion: currentVersion,
      updateChecker: const UpdateChecker(),
      enableUpdateDialog: enableUpdateDialog,
    );
    return service.checkStatus();
  }

  /// Releases resources used by the orchestrator.
  void dispose() {
    _rcUpdateSub?.cancel();
    _controller.close();
  }
}
