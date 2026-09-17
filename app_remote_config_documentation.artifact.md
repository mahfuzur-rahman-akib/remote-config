# `app_remote_config` Documentation

The `app_remote_config` package is a specialized local package designed to handle Firebase Remote Config operations, including maintenance modes, force/soft updates, and feature flag management. It is architected following Clean Architecture principles and is decoupled from any specific DI framework for maximum portability.

## Installation

Add the local package to your project's `pubspec.yaml`:

```yaml
dependencies:
  app_remote_config:
    path: packages/app_remote_config
```

Then run `flutter pub get` and, if using `injectable`, run the build runner to generate the DI code:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Architecture

The package follows a **Clean Architecture** structure and is **DI-agnostic** (it does not depend on `injectable` or `get_it` internally).

*   **Core**: Centralized keys, defaults, and utilities like `SemanticVersion`.
*   **Data**: Implementations of Firebase data sources and repositories.
*   **Domain**: Pure business logic, including configuration entities and single-responsibility use cases.
*   **Presentation**: Reusable UI components and helpers.

## Project Structure

```text
packages/app_remote_config/
├── lib/
│   ├── app_remote_config.dart          # Main entry point (exports)
│   └── src/
│       ├── core/
│       │   ├── constants/
│       │   │   ├── remote_config_defaults.dart
│       │   │   └── remote_config_keys.dart
│       │   ├── exceptions/
│       │   │   └── remote_config_exception.dart
│       │   └── utils/
│       │       ├── semantic_version.dart
│       │       └── update_checker.dart
│       ├── data/
│       │   ├── datasources/
│       │   │   └── firebase_remote_config_datasource.dart
│       │   ├── models/
│       │   │   └── app_config_model.dart
│       │   └── repositories/
│       │       └── remote_config_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── app_config.dart
│       │   │   ├── feature_config.dart
│       │   │   ├── maintenance_config.dart
│       │   │   └── update_config.dart
│       │   ├── repositories/
│       │   │   └── remote_config_repository.dart
│       │   ├── services/
│       │   │   └── remote_config_startup_service.dart
│       │   └── usecases/
│       │       ├── check_maintenance_use_case.dart
│       │       ├── check_update_use_case.dart
│       │       ├── fetch_config_use_case.dart
│       │       └── get_feature_flag_use_case.dart
│       └── presentation/
│           ├── remote_config_gate.dart
│           └── remote_config_ui_helper.dart
├── pubspec.yaml
└── README.md
```

## Requirements

*   **Flutter SDK**: `^3.8.0` (Note: Uses `WillPopScope`, which is deprecated on Flutter 3.12+; see Technical Details).
*   **Firebase Project**: Remote Config enabled in the Firebase Console.
*   **Platform Configuration**: Valid `google-services.json` (Android) and `GoogleService-Info.plist` (iOS).

## Remote Config Schema

Configure the following keys in your Firebase Remote Config console:

| Key | Value Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `maintenance_enabled` | Boolean | `false` | Enable/Disable maintenance mode |
| `maintenance_title` | String | "Under Maintenance" | Title shown in maintenance UI |
| `maintenance_message` | String | "..." | Message shown in maintenance UI |
| `force_update` | Boolean | `false` | Manually trigger a mandatory update |
| `minimum_supported_version` | String | "1.0.0" | Semantic version (x.y.z) required to run |
| `latest_version` | String | "1.0.0" | Latest semantic version for soft updates |
| `update_url_android` | String | "" | Play Store URL |
| `update_url_ios` | String | "" | App Store URL |
| `feature_*` | Boolean | `false` | Any key prefixed with `feature_` is collected automatically |

## Dependency Injection (DI)

Since the package is DI-agnostic, you must register its components in your application's DI container.

### Using `injectable` (Example)

In your `module.dart`:

```dart
import 'package:app_remote_config/app_remote_config.dart' as arc;

@module
abstract class MyRemoteConfigModule {
  @singleton
  FirebaseRemoteConfig get firebaseRemoteConfig => FirebaseRemoteConfig.instance;

  @singleton
  arc.UpdateChecker get updateChecker => const arc.UpdateChecker();

  @singleton
  arc.FirebaseRemoteConfigDataSource dataSource(FirebaseRemoteConfig rc) =>
      arc.FirebaseRemoteConfigDataSource(rc, minimumFetchInterval: const Duration(hours: 1));

  @singleton
  arc.RemoteConfigRepository repository(arc.FirebaseRemoteConfigDataSource ds) =>
      arc.RemoteConfigRepositoryImpl(ds);

  @singleton
  arc.RemoteConfigStartupService startupService(
    arc.RemoteConfigRepository repo,
    arc.UpdateChecker checker,
    PackageInfo packageInfo,
  ) =>
      arc.RemoteConfigStartupService(
        repository: repo,
        currentVersion: packageInfo.version,
        updateChecker: checker,
      );

  // Optional: Standalone use cases for piecemeal checks or manual refresh
  @singleton
  arc.FetchConfigUseCase fetchConfigUseCase(arc.RemoteConfigRepository repo) =>
      arc.FetchConfigUseCase(repo);

  @singleton
  arc.CheckMaintenanceUseCase checkMaintenanceUseCase(arc.RemoteConfigRepository repo) =>
      arc.CheckMaintenanceUseCase(repo);

  @singleton
  arc.CheckUpdateUseCase checkUpdateUseCase(
    arc.RemoteConfigRepository repo,
    arc.UpdateChecker checker,
  ) =>
      arc.CheckUpdateUseCase(repo, updateChecker: checker);

  @singleton
  arc.GetFeatureFlagUseCase getFeatureFlagUseCase(arc.RemoteConfigRepository repo) =>
      arc.GetFeatureFlagUseCase(repo);
}
```

### Manual Wiring (No DI Framework)

```dart
final dataSource = arc.FirebaseRemoteConfigDataSource(FirebaseRemoteConfig.instance);
final repository = arc.RemoteConfigRepositoryImpl(dataSource);
final startupService = arc.RemoteConfigStartupService(
  repository: repository,
  currentVersion: '1.0.0',
);
```

## Detailed Usage

### 1. Using BLoC/Cubit (Recommended)

Delegate the startup logic to `RemoteConfigStartupService` to ensure a consistent flow.

```dart
@singleton
class RemoteConfigCubit extends Cubit<RemoteConfigState> {
  final RemoteConfigStartupService _service;

  RemoteConfigCubit(this._service) : super(const RemoteConfigState());

  Future<void> init() async {
    emit(state.copyWith(status: const BaseStatus.loading()));

    final result = await _service.checkStatus();

    emit(state.copyWith(
      status: const BaseStatus.success(),
      config: result.config,
      startupStatus: result.status,
    ));
  }
}
```

### 2. Using `RemoteConfigGate` (Drop-in UI)

For a quick "gate" that blocks the app during loading, maintenance, or force updates:

```dart
RemoteConfigGate(
  repository: injector<RemoteConfigRepository>(),
  currentVersion: '1.0.0',
  loadingView: CircularProgressIndicator(),
  child: MainAppScreen(),
  onReady: (config) => print('App initialized with: ${config.features.flags.length} flags'),
)
```

### 3. UI Helpers

For custom startup flows where you don't want to use `RemoteConfigGate`'s full-screen UI, you can trigger individual dialogs manually.

```dart
// Show a non-dismissible maintenance dialog
RemoteConfigUIHelper.showMaintenanceDialog(
  context,
  config: state.config!.maintenance,
);

// Show an update dialog (force or soft)
RemoteConfigUIHelper.showUpdateDialog(
  context,
  config: state.config!.update,
  isForceUpdate: true,
);
```

### 4. Feature Flags

Access feature flags via `GetFeatureFlagUseCase`. You can use typed wrappers for built-in flags or generic access for project-specific flags.

```dart
final featureFlags = injector<GetFeatureFlagUseCase>();

// Generic access (works for any 'feature_*' key in Firebase)
if (featureFlags.getFlag('feature_my_custom_flag')) {
  // ...
}

// Typed convenience wrappers for standard package flags
if (featureFlags.isNewHomeEnabled()) {
  // ...
}
```

## Technical Details

### Fetch & Fallback
*   **Fetch Interval**: Configurable via `FirebaseRemoteConfigDataSource(rc, minimumFetchInterval: ...)`.
*   **Fallback**: If `fetchConfig()` throws — including on first launch before any successful fetch — the startup flow falls back to `repository.config`, which is the last successfully parsed config, or `AppConfig.empty()` if none has ever succeeded. Consumers should treat `ready` status as **"safe to proceed"**, not "guaranteed live config."

### Version Comparison
The `SemanticVersion` utility parses `x.y.z` strings.
> [!CAUTION]
> It currently only handles numeric triplets. Build numbers (`+1`) and pre-release tags (`-beta`) are **not** supported and may cause incorrect comparison results.

### Compatibility
*   **PopScope**: The package currently uses `WillPopScope` for compatibility with Flutter `^3.8.0`. For projects on Flutter `3.12+`, `WillPopScope` is deprecated and should ideally be replaced with `PopScope` if upgrading the package's minimum SDK version.

## Testing & Mocking

The package's architecture makes it easy to mock configuration for unit and widget tests.

```dart
class MockRemoteConfigRepository extends Mock implements RemoteConfigRepository {}

final mockRepo = MockRemoteConfigRepository();
when(() => mockRepo.config).thenReturn(AppConfig(
  maintenance: MaintenanceConfig(enabled: true, title: 'Mock', message: '...'),
  update: UpdateConfig.empty(),
  features: FeatureConfig(flags: {'feature_test': true}),
));
```
