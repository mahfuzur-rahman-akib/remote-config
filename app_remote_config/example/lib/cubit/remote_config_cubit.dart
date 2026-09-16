import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_remote_config/lib/app_remote_config.dart';
import 'remote_config_state.dart';

class RemoteConfigCubit extends Cubit<RemoteConfigState> {
  StreamSubscription<AppConfig>? _configSubscription;
  final String currentVersion;

  RemoteConfigCubit({required this.currentVersion}) : super(const RemoteConfigState()) {
    _init();
  }

  void _init() {
    _configSubscription = AppRemoteConfig.instance.watchConfig().listen(
      (config) async {
        emit(state.copyWith(config: config, isLoading: true));
        await _checkStartupStatus(config);
      },
      onError: (error) {
        emit(state.copyWith(errorMessage: error.toString(), isLoading: false));
      },
    );
  }

  Future<void> _checkStartupStatus(AppConfig config) async {
    try {
      final result = await AppRemoteConfig.instance.checkStartup(currentVersion);
      emit(state.copyWith(status: result.status, isLoading: false, errorMessage: null));
    } catch (e) {
      emit(state.copyWith(status: RemoteConfigStartupStatus.ready, isLoading: false));
    }
  }

  Future<void> refreshConfig() async {
    emit(state.copyWith(isLoading: true));
    try {
      final config = await AppRemoteConfig.instance.refresh();
      await _checkStartupStatus(config);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isLoading: false));
    }
  }

  @override
  Future<void> close() {
    _configSubscription?.cancel();
    return super.close();
  }
}
