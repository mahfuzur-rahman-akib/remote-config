import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../domain/entities/maintenance_config.dart';
import '../domain/entities/update_config.dart';

class RemoteConfigUIHelper {
  const RemoteConfigUIHelper._();

  static Future<void> showMaintenanceDialog(
    BuildContext context,
    MaintenanceConfig config,
  ) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: Text(config.title),
          content: Text(config.message),
        ),
      ),
    );
  }

  static Future<void> showUpdateDialog(
    BuildContext context, {
    required UpdateConfig config,
    required bool isForceUpdate,
    VoidCallback? onStayOnVersion,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: !isForceUpdate,
      builder: (context) => WillPopScope(
        onWillPop: () async => !isForceUpdate,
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
