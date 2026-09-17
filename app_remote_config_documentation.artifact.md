# `app_remote_config` Documentation

The `app_remote_config` package is a specialized local package designed to handle Firebase Remote Config operations, including maintenance modes, force/soft updates, feature flag management, and in-app review prompting. It is architected for simplicity, using a singleton facade that removes the need for external Dependency Injection (DI) frameworks.

## Installation

Add the local package to your project's `pubspec.yaml`:

```yaml
dependencies:
  app_remote_config:
    path: packages/app_remote_config
  shared_preferences: ^2.5.2
  in_app_review: ^2.0.9
```

## Architecture

The package follows a **Clean Architecture** structure and is **DI-free**. It exposes a single entry point via the `AppRemoteConfig` facade.

*   **Core**: Centralized keys, defaults, and utilities.
*   **Data**: Firebase and local storage (SharedPrefs) implementations.
*   **Domain**: Pure business logic and entities.
*   **Review**: Vertical slice for in-app review logic (internal).
*   **Presentation**: Reusable UI components like `RemoteConfigGate`.

## Project Structure

```text
packages/app_remote_config/
├── lib/
│   ├── app_remote_config.dart          # Public exports
│   └── src/
│       ├── app_remote_config_facade.dart # Main entry point
│       ├── core/ ...
│       ├── data/ ...
│       ├── domain/ ...
│       ├── presentation/ ...
│       └── review/                     # In-app review logic (internal)
├── pubspec.yaml
└── README.md
```

## Remote Config Schema

Configure the following keys in your Firebase Remote Config console:

### Maintenance & Updates
| Key | Value Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `maintenance_enabled` | Boolean | `false` | Enable/Disable maintenance mode |
| `maintenance_title` | String | "Under Maintenance" | Title shown in maintenance UI |
| `maintenance_message` | String | "..." | Message shown in maintenance UI |
| `force_update` | Boolean | `false` | Manually trigger a mandatory update |
| `minimum_supported_version` | String | "1.0.0" | Version (x.y.z) required to run |
| `latest_version` | String | "1.0.0" | Latest version for soft updates |

### In-App Review
| Key | Value Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `review_enabled` | Boolean | `false` | Enable the review prompt feature |
| `review_min_good_sessions` | Number | `3` | "Good" events needed before prompting |
| `review_max_bad_sessions` | Number | `2` | "Bad" events before disabling prompt |
| `review_cooldown_days` | Number | `0` | Days to wait between prompts |

## Initialization

Initialize the package once after `Firebase.initializeApp()`:

```dart
await AppRemoteConfig.instance.initialize(
  minimumFetchInterval: const Duration(hours: 1),
);
```

## Usage

### 1. Startup Check
Check for maintenance or updates during app launch:

```dart
final result = await AppRemoteConfig.instance.checkStartup(packageInfo.version);
if (result.status == RemoteConfigStartupStatus.maintenance) {
  // Show maintenance screen
}
```

### 2. Feature Flags
Access any key from Remote Config as a boolean flag:

```dart
if (AppRemoteConfig.instance.getFlag('new_feature_enabled')) {
  // ...
}
```

### 3. In-App Review
Trigger a "good" event (e.g., successful purchase, finished level). The package automatically evaluates if it should show the rating prompt based on Remote Config thresholds.

```dart
// Returns true if the prompt was shown
await AppRemoteConfig.instance.recordGoodSession(context);
```

### 4. `RemoteConfigGate` (UI Wrapper)
Use the `RemoteConfigGate` to automatically handle maintenance and update dialogs:

```dart
RemoteConfigGate(
  status: startupStatus,
  config: appConfig,
  navigatorKey: myNavigatorKey,
  child: MyAppHome(),
)
```

## Technical Details

### Real-time Updates
The package automatically listens for Firebase Remote Config real-time updates and refreshes the internal state. You can watch for these changes:

```dart
AppRemoteConfig.instance.watchConfig().listen((config) {
  print('Config updated: ${config.features.flags}');
});
```

### Local Persistence
Review state (session counts, decline status) is persisted locally using `shared_preferences`.

### Testing
Use the debug injection methods to provide mock implementations in tests:

```dart
AppRemoteConfig.instance.debugInjectCore(mockCore);
AppRemoteConfig.instance.debugInjectReviewController(mockController);
```
