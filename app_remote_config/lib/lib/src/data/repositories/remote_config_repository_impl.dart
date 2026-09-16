import '../../domain/entities/app_config.dart';
import '../../domain/repositories/remote_config_repository.dart';
import '../datasources/firebase_remote_config_datasource.dart';
import '../models/app_config_model.dart';

class RemoteConfigRepositoryImpl implements RemoteConfigRepository {
  final FirebaseRemoteConfigDataSource _dataSource;
  AppConfig _config = AppConfig.empty();
  bool _isInitialized = false;

  RemoteConfigRepositoryImpl(this._dataSource);

  @override
  AppConfig get config => _config;

  @override
  bool get isInitialized => _isInitialized;

  @override
  Future<AppConfig> fetchConfig() async {
    if (!_isInitialized) {
      await _dataSource.initialize();
      _isInitialized = true;
    }

    try {
      await _dataSource.fetchAndActivate();
      _config = AppConfigModel.fromDataSource(_dataSource);
    } catch (_) {
      // On failure, we still return the current config (which might be defaults)
      // and update it from the datasource anyway, as Firebase has local persistence.
      _config = AppConfigModel.fromDataSource(_dataSource);
    }

    return _config;
  }

  @override
  Future<void> refresh() async {
    await fetchConfig();
  }
}
