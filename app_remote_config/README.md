# App Remote Config

A production-ready, reusable Firebase Remote Config package for Flutter. Built with **Clean Architecture**, this package provides a robust foundation for managing app maintenance and force/soft updates while remaining decoupled from any specific state management or DI framework.

## Features

-   **Maintenance Mode**: Block app access with remote-controlled titles and messages.
-   **Force & Soft Updates**: Intelligent version comparison (Semantic Versioning) to nudge or force users to the latest release.
-   **Realtime Updates**: Automatically listens to Firebase `onConfigUpdated` and notifies listeners live.
-   **Plug-and-Play UI**: Built-in `RemoteConfigStatusHandler` for zero-boilerplate startup management.
-   **Single Entry Point**: Easy-to-use `AppRemoteConfig.instance` facade.
-   **Offline Support**: Automatically falls back to the last successfully cached configuration.
-   **DI Agnostic**: Pure Dart/Flutter package with no dependencies on `injectable` or `get_it`.

---

## 1. Installation

Add the local package to your `pubspec.yaml`:

```yaml
dependencies:
  app_remote_config:
    path: packages/app_remote_config
```

---

## 2. Firebase Console Setup

Configure the following keys in your Firebase Remote Config console.

| Key | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `maintenance_enabled` | Boolean | `false` | Enable/Disable maintenance mode blocker |
| `maintenance_title` | String | "Under Maintenance" | Title for the maintenance screen |
| `maintenance_message` | String | "..." | Detailed maintenance message |
| `force_update` | Boolean | `false` | Manually force all versions to update |
| `minimum_supported_version` | String | "1.0.0" | x.y.z version required to run the app |
| `latest_version` | String | "1.0.0" | Latest available x.y.z version |
| `update_url_android` | String | "" | Play Store link |
| `update_url_ios` | String | "" | App Store link |

---

## 3. Usage

### Initialize the Facade

Call `initialize()` once at app startup, after `Firebase.initializeApp()`.

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Initialize the Remote Config facade
  await AppRemoteConfig.instance.initialize(
    minimumFetchInterval: const Duration(hours: 1),
  );
  
  runApp(const MyApp());
}
```

### Option A: Using BLoC/Cubit (Recommended)

Delegate the startup logic to `AppRemoteConfig.instance`. Use `RemoteConfigStatusHandler` to manage the UI dialogs.

#### Sample Cubit Code:

```dart
class RemoteConfigCubit extends Cubit<RemoteConfigState> {
  RemoteConfigCubit() : super(const RemoteConfigState());
  StreamSubscription? _subscription;

  Future<void> init() async {
    emit(state.copyWith(status: const Loading()));

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final version = packageInfo.version;

      // 1. Initial check (Maintenance/Updates)
      final result = await AppRemoteConfig.instance.checkStartup(version);
      emit(state.copyWith(
        status: const Success(),
        config: result.config,
        startupStatus: result.status,
      ));

      // 2. Watch for realtime updates
      _subscription?.cancel();
      _subscription = AppRemoteConfig.instance.watchConfig().listen((_) async {
        final update = await AppRemoteConfig.instance.checkStartup(version);
        emit(state.copyWith(config: update.config, startupStatus: update.status));
      });
    } catch (e) {
      emit(state.copyWith(status: const Failure()));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
```

#### Global UI Integration:

```dart
MaterialApp.router(
  builder: (context, child) {
    return BlocBuilder<RemoteConfigCubit, RemoteConfigState>(
      builder: (context, state) {
        return RemoteConfigStatusHandler(
          status: state.startupStatus,
          config: state.config,
          navigatorKey: rootNavigatorKey,
          child: child!,
        );
      },
    );
  },
);
```

### Option B: Manual Listener Approach

If you prefer to handle updates manually without BLoC, subscribe to the `watchConfig` stream directly in your root widget.

```dart
class MyRootWidget extends StatefulWidget {
  @override
  State<MyRootWidget> createState() => _MyRootWidgetState();
}

class _MyRootWidgetState extends State<MyRootWidget> {
  StreamSubscription? _sub;
  RemoteConfigStartupResult? _lastResult;

  @override
  void initState() {
    super.initState();
    _sub = AppRemoteConfig.instance.watchConfig().listen((_) async {
      final result = await AppRemoteConfig.instance.checkStartup('1.0.0');
      setState(() => _lastResult = result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return RemoteConfigStatusHandler(
      status: _lastResult?.status ?? RemoteConfigStartupStatus.ready,
      config: _lastResult?.config,
      navigatorKey: rootNavigatorKey,
      child: const MainContent(),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
```

---

## 4. How to add more parameters

To extend the configuration with new parameters, follow these steps:

1.  **Update `RemoteConfigKeys`**: Add your new key in `lib/src/core/constants/remote_config_keys.dart`.
    ```dart
    static const myNewKey = 'my_new_key';
    ```
2.  **Update Entity**: Add the field to `AppConfig` or create a new sub-config entity in `lib/src/domain/entities/`.
3.  **Update Model Mapper**: In `lib/src/data/models/app_config_model.dart`, map the new key from the data source.
    ```dart
    myNewField: dataSource.getString(RemoteConfigKeys.myNewKey),
    ```
4.  **Expose via Facade**: (Optional) Add a convenience method to `AppRemoteConfig` in `lib/src/app_remote_config_facade.dart`.
    ```dart
    String getMyNewField() => getConfig().myNewField;
    ```

---

## Technical Details

-   **Caching**: Control fetch frequency via `minimumFetchInterval` (default: 1 hour).
-   **Realtime**: Uses Firebase's `onConfigUpdated` to push changes live to your app.
-   **Versioning**: Supports `x.y.z` format. Build numbers (`+1`) are ignored.
-   **Fallback**: Always provides the last successfully parsed config if the network fetch fails.
