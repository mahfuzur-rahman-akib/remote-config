import 'package:flutter/material.dart';
import '../app_remote_config_facade.dart';
import '../domain/entities/app_config.dart';
import '../domain/services/remote_config_startup_service.dart';
import 'remote_config_ui_helper.dart';

class RemoteConfigStatusHandler extends StatefulWidget {
  final RemoteConfigStartupStatus status;
  final AppConfig? config;
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  const RemoteConfigStatusHandler({
    super.key,
    required this.status,
    this.config,
    required this.navigatorKey,
    required this.child,
  });

  @override
  State<RemoteConfigStatusHandler> createState() =>
      _RemoteConfigStatusHandlerState();
}

class _RemoteConfigStatusHandlerState extends State<RemoteConfigStatusHandler> {
  bool _isDialogShowing = false;

  @override
  void didUpdateWidget(RemoteConfigStatusHandler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status || oldWidget.config != widget.config) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleStatus());
    }
  }

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure the navigator is ready
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleStatus());
  }

  void _handleStatus() {
    final ctx = widget.navigatorKey.currentState?.context;
    if (ctx == null || widget.config == null) return;

    // Pop any existing remote config dialog before showing a new one
    if (_isDialogShowing) {
      Navigator.of(ctx, rootNavigator: true).pop();
      _isDialogShowing = false;
    }

    if (widget.status == RemoteConfigStartupStatus.maintenance) {
      _isDialogShowing = true;
      RemoteConfigUIHelper.showMaintenanceDialog(
        ctx,
        widget.config!.maintenance,
      );
      return;
    }

    final isForceUpdate =
        widget.status == RemoteConfigStartupStatus.forceUpdate;
    final isSoftUpdate = widget.status == RemoteConfigStartupStatus.softUpdate;

    if (isForceUpdate || isSoftUpdate) {
      _isDialogShowing = true;

      RemoteConfigUIHelper.showUpdateDialog(
        ctx,
        config: widget.config!.update,
        isForceUpdate: isForceUpdate,
        onStayOnVersion: () {
          _isDialogShowing = false;
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
