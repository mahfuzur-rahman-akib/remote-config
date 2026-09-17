# App Remote Config

A production-ready, reusable Firebase Remote Config package for Flutter. Built with **Clean Architecture**, this package provides a robust foundation for managing app maintenance, force/soft updates, feature flags, and in-app reviews.

## Features

-   **Maintenance Mode**: Block app access with remote-controlled titles and messages.
-   **Force & Soft Updates**: Intelligent version comparison (Semantic Versioning) to nudge or force users to the latest release.
-   **In-App Review**: Data-driven rating prompts based on session counts and cooldowns.
-   **Realtime Updates**: Automatically listens to Firebase `onConfigUpdated` and notifies listeners live.
-   **Plug-and-Play UI**: Built-in `RemoteConfigGate` for zero-boilerplate startup management.
-   **Single Entry Point**: Easy-to-use `AppRemoteConfig.instance` facade.
-   **DI Free**: No dependencies on `injectable` or `get_it`.

---

## 1. Installation

Add the local package and its dependencies to your `pubspec.yaml`:

```yaml
dependencies:
  app_remote_config:
    path: packages/app_remote_config
  shared_preferences: ^2.5.2
  in_app_review: ^2.0.9
```

---

## 2. Firebase Console Setup

### Maintenance & Updates
| Key | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `maintenance_enabled` | Boolean | `false` | Enable/Disable maintenance mode blocker |
| `force_update` | Boolean | `false` | Manually force all versions to update |
| `minimum_supported_version` | String | "1.0.0" | x.y.z version required to run the app |
| `latest_version` | String | "1.0.0" | Latest available x.y.z version |

### In-App Review
| Key | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `review_enabled` | Boolean | `false` | Enable the review prompt feature |
| `review_min_good_sessions` | Number | `3` | "Good" events needed before prompting |
| `review_max_bad_sessions` | Number | `2` | "Bad" events before disabling prompt |
| `review_cooldown_days` | Number | `0` | Days to wait between prompts |

---

## 3. Usage

### Initialize

Call `initialize()` once at app startup, after `Firebase.initializeApp()`.

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  await AppRemoteConfig.instance.initialize(
    minimumFetchInterval: const Duration(hours: 1),
  );
  
  runApp(const MyApp());
}
```

### Checking Startup Status

Determine if the app should be blocked by maintenance or forced to update:

```dart
final result = await AppRemoteConfig.instance.checkStartup('1.0.0');
if (result.status == RemoteConfigStartupStatus.maintenance) {
  // Show maintenance UI
}
```

### Feature Flags

Generic access for any key in Firebase:

```dart
if (AppRemoteConfig.instance.getFlag('feature_new_ui')) {
  // ...
}
```

### In-App Review Prompting

Trigger a "good" event (e.g., level completed, transaction success). The package decides if a prompt should be shown based on your Remote Config thresholds.

```dart
// Returns true if a dialog was shown
await AppRemoteConfig.instance.recordGoodSession(context);
```

### UI Integration

Use `RemoteConfigGate` at the root of your app to automatically handle maintenance and update dialogs.

```dart
MaterialApp(
  builder: (context, child) {
    return RemoteConfigGate(
      status: startupStatus,
      config: appConfig,
      navigatorKey: rootNavigatorKey,
      child: child!,
    );
  },
  home: const HomeScreen(),
);
```

---

## 4. Documentation

For detailed architecture overview, schema details, and advanced usage, see [app_remote_config_documentation.artifact.md](app_remote_config_documentation.artifact.md).
