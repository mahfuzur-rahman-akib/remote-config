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

### Remote Config Startup Status

The `RemoteConfigStartupStatus` enum is a critical part of the package that summarizes the app's operational state based on the fetched configuration and the current app version.

#### Why is it needed?
It centralizes the complex logic of:
- Checking if maintenance mode is enabled.
- Comparing the current app version against the minimum supported version (Force Update).
- Comparing the current app version against the latest available version (Soft Update).

Instead of handling these checks manually in your UI or BLoC, the package provides a single status that tells you exactly how to proceed.

#### When to use it?
- **During Startup**: Call `checkStartup(version)` to determine if the user should be blocked by a maintenance screen or forced to update before reaching the home screen.
- **During Runtime**: Use `watchConfig()` to listen for real-time changes. If a developer enables maintenance mode in the Firebase Console, the status will change immediately, allowing you to react dynamically.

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

Manage your remote config state using a Cubit. This allows you to handle loading states, errors, and real-time updates cleanly.

#### Sample State (Freezed):

```dart
@freezed
class RemoteConfigState with _$RemoteConfigState {
  const factory RemoteConfigState({
    AppConfig? config,
    @Default(RemoteConfigStartupStatus.ready) RemoteConfigStartupStatus status,
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _RemoteConfigState;
}
```

#### Sample Cubit Code:

```dart
class RemoteConfigCubit extends Cubit<RemoteConfigState> {
  StreamSubscription<AppConfig>? _configSubscription;
  final String currentVersion;

  RemoteConfigCubit({required this.currentVersion}) : super(const RemoteConfigState()) {
    _init();
  }

  void _init() {
    // Watch for config changes (initial fetch + realtime updates)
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

  @override
  Future<void> close() {
    _configSubscription?.cancel();
    return super.close();
  }
}
```

#### Global UI Integration:

Use `RemoteConfigStatusHandler` at the root of your app to automatically show maintenance or update dialogs based on the `status`.

```dart
MaterialApp(
  builder: (context, child) {
    return BlocBuilder<RemoteConfigCubit, RemoteConfigState>(
      builder: (context, state) {
        return RemoteConfigStatusHandler(
          status: state.status,
          config: state.config,
          child: child!,
        );
      },
    );
  },
  home: const HomeScreen(),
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
