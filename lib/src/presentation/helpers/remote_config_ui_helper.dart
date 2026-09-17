import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/maintenance_config.dart';
import '../../domain/entities/update_config.dart';

/// Helper class for displaying standard Remote Config related UI elements.
class RemoteConfigUIHelper {
  const RemoteConfigUIHelper._();

  /// Displays a non-dismissible dialog indicating the app is under maintenance.
  static Future<void> showMaintenanceDialog(
    BuildContext context,
    MaintenanceConfig config,
  ) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(config.title),
          content: Text(config.message),
        ),
      ),
    );
  }

  /// Displays a dialog prompting the user to update the application.
  ///
  /// [isForceUpdate] determines if the user can dismiss the dialog.
  /// [onStayOnVersion] is called if the user chooses to dismiss a soft update.
  static Future<void> showUpdateDialog(
    BuildContext context, {
    required UpdateConfig config,
    required bool isForceUpdate,
    VoidCallback? onStayOnVersion,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: !isForceUpdate,
      builder: (context) => PopScope(
        canPop: !isForceUpdate,
        child: AlertDialog(
          title: Text(config.title),
          content: Text(config.message),
          actions: [
            if (!isForceUpdate)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onStayOnVersion?.call();
                },
                child: const Text('Later'),
              ),
            ElevatedButton(
              onPressed: () async {
                final url = Theme.of(context).platform == TargetPlatform.iOS
                    ? config.iosUrl
                    : config.androidUrl;
                if (url.isNotEmpty) {
                  final uri = Uri.parse(url);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                }
              },
              child: const Text('Update Now'),
            ),
          ],
        ),
      ),
    );
  }
}
