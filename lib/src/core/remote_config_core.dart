import 'dart:async';
import '../data/datasources/firebase_remote_config_datasource.dart';
import '../domain/entities/app_config.dart';
import '../domain/repositories/remote_config_repository.dart';
import '../domain/services/remote_config_startup_service.dart';
import '../core/utils/update_checker.dart';

/// Internal glue between the repository, the realtime listener, and the
/// public facade. Not exported — consumers never construct this directly.
class RemoteConfigCore {
  final RemoteConfigRepository repository;
  final FirebaseRemoteConfigDataSource? _dataSource;
  final _controller = StreamController<AppConfig>.broadcast();
  StreamSubscription? _rcUpdateSub;

  RemoteConfigCore(
    this.repository, {
    FirebaseRemoteConfigDataSource? dataSource,
  }) : _dataSource = dataSource;

  Future<AppConfig> init() async {
    final config = await repository.fetchConfig();
    if (!_controller.isClosed) _controller.add(config);
    _listenForRealtimeUpdates();
    return config;
  }

  void _listenForRealtimeUpdates() {
    final ds = _dataSource;
    if (ds == null) return; // fake/test repos have no live data source
    _rcUpdateSub = ds.onConfigUpdated.listen(
      (update) async {
        try {
          // Explicitly pass updated keys to force activation or reload accurately
          await ds.activateUpdatedConfig();
          // Always invoke repository.fetchConfig to reload fresh values from cache model
          final config = await repository.fetchConfig();
          if (!_controller.isClosed) _controller.add(config);
        } catch (_) {
          // A dropped realtime update shouldn't crash the app.
        }
      },
      onError: (error) {
        // Re-establish real-time updates subscription if dropped due to network hiccups
        _rcUpdateSub?.cancel();
        Future.delayed(const Duration(seconds: 5), () {
          _listenForRealtimeUpdates();
        });
      },
      cancelOnError: true,
    );
  }

  Future<AppConfig> refresh() async {
    final config = await repository.fetchConfig();
    if (!_controller.isClosed) _controller.add(config);
    return config;
  }

  Stream<AppConfig> watchConfig() async* {
    yield repository.config;
    yield* _controller.stream;
  }

  Future<RemoteConfigStartupResult> checkStartup(String currentVersion) {
    final service = RemoteConfigStartupService(
      repository: repository,
      currentVersion: currentVersion,
      updateChecker: const UpdateChecker(),
    );
    return service.checkStatus();
  }

  void dispose() {
    _rcUpdateSub?.cancel();
    _controller.close();
  }
}
