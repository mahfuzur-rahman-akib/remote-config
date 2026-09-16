import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:app_remote_config/lib/app_remote_config.dart';

part 'remote_config_state.freezed.dart';

@freezed
sealed class RemoteConfigState with _$RemoteConfigState {
  const factory RemoteConfigState({
    AppConfig? config,
    @Default(RemoteConfigStartupStatus.ready) RemoteConfigStartupStatus status,
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _RemoteConfigState;
}
