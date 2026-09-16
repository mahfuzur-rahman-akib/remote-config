# App Remote Config Example

This example demonstrates how to integrate `app_remote_config` with the **Cubit** state management pattern.

## Key Components

### 1. RemoteConfigCubit
Located in `lib/cubit/remote_config_cubit.dart`, this Cubit:
- Initializes the remote config listener.
- Handles real-time updates using `watchConfig()`.
- Uses `RemoteConfigStartupStatus` to track whether the app needs maintenance or an update.

### 2. RemoteConfigState
Located in `lib/cubit/remote_config_state.dart`, this state uses **Freezed** to store:
- `config`: The current `AppConfig` object.
- `status`: The current `RemoteConfigStartupStatus` (ready, maintenance, forceUpdate, softUpdate).
- `isLoading`: A boolean for UI loading indicators.
- `errorMessage`: Captured errors during fetch.

### 3. RemoteConfigStatusHandler
The example shows how to wrap your `MaterialApp`'s builder with `RemoteConfigStatusHandler`. This widget listens to the Cubit's state and automatically displays:
- A full-screen maintenance blocker.
- A non-dismissible force update dialog.
- A dismissible soft update nudge.

## How to run
1. Ensure you have a Firebase project set up.
2. Add your `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) to the respective folders.
3. Configure the Remote Config keys in the Firebase Console as described in the [root README](../README.md).
4. Run `flutter run`.
