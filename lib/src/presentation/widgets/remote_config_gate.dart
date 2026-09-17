import 'package:flutter/material.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/services/remote_config_startup_service.dart';
import '../helpers/remote_config_ui_helper.dart';

/// A widget that "gates" the application flow based on the remote configuration.
///
/// It automatically displays maintenance or update dialogs when the 
/// [status] indicates that the user should be blocked or notified.
class RemoteConfigGate extends StatefulWidget {
  /// The current startup status determined by the Remote Config service.
  final RemoteConfigStartupStatus status;

  /// The current application configuration.
  final AppConfig? config;

  /// The navigator key used to show dialogs.
  final GlobalKey<NavigatorState> navigatorKey;

  /// The widget to display if no gating is required.
  final Widget child;

  const RemoteConfigGate({
    super.key,
    required this.status,
    this.config,
    required this.navigatorKey,
    required this.child,
  });

  @override
  State<RemoteConfigGate> createState() => _RemoteConfigGateState();
}

class _RemoteConfigGateState extends State<RemoteConfigGate> {
  bool _isDialogShowing = false;

  @override
  void didUpdateWidget(RemoteConfigGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status || oldWidget.config != widget.config) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleStatus());
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleStatus());
  }

  void _handleStatus() {
    final ctx = widget.navigatorKey.currentState?.context;
    if (ctx == null || widget.config == null) return;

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
