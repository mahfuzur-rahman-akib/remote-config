# Refactor Plan: App Remote Config

Refactor the package to improve understandability and maintainability by establishing a consistent layered structure and cleaning up internal orchestration logic.

## Proposed Structure

The package will follow a strict Layered Architecture to separate concerns clearly.

```
lib/
├── app_remote_config.dart             # Public exports
└── src/
    ├── app_remote_config.dart         # The main Facade class (renamed from facade.dart)
    ├── core/
    │   ├── constants/                 # Keys and default values
    │   ├── exceptions/                # Domain-specific exceptions
    │   └── utils/                     # Versioning and update checkers
    ├── domain/
    │   ├── entities/                  # Pure data classes (AppConfig, ReviewConfig, etc.)
    │   ├── repositories/              # Abstract interfaces for Data layer
    │   └── logic/                     # Pure business logic (e.g., ReviewDecisionEngine)
    ├── data/
    │   ├── datasources/               # External APIs (Firebase, SharedPreferences)
    │   ├── models/                    # DTOs and Data layer mapping
    │   └── repositories/              # Implementations of Domain repositories
    ├── logic/
    │   ├── remote_config_orchestrator.dart # Internal glue (replaces RemoteConfigCore)
    │   └── review_controller.dart          # Internal review flow management
    └── presentation/
        ├── widgets/                   # UI Components (RemoteConfigGate)
        └── helpers/                   # UI Utilities (RemoteConfigUIHelper)
```

## Key Changes

### 1. Structure Reorganization
- Move `lib/src/review/` content into the appropriate layers (`domain/`, `data/`, `logic/`, `presentation/`).
- Rename `lib/src/app_remote_config_facade.dart` to `lib/src/app_remote_config.dart`.
- Move `lib/src/core/remote_config_core.dart` to `lib/src/logic/remote_config_orchestrator.dart` to clarify its role as an internal manager rather than a "core" utility.

### 2. Code Quality & Maintainability
- **Docstrings**: Add KDocs to all public and key internal classes/methods.
- **Privacy**: Ensure internal-only classes (Orchestrator, Controller, Repositories) are not exported in `lib/app_remote_config.dart`.
- **Consistency**: Use consistent naming conventions (e.g., `arc_` prefix for local storage keys).
- **Decoupling**: Ensure `AppConfigModel` doesn't leak into the domain layer; it should strictly be a Data layer concern.

### 3. Cleanup
- Remove any redundant classes or unused imports.
- Standardize error handling using the defined `RemoteConfigException` hierarchy.

## User Review Required

> [!IMPORTANT]
> The `review/` vertical slice will be dissolved into the standard layers (`domain`, `data`, `logic`). This makes the package more consistent but spreads the review feature across multiple directories.

## Proposed Changes

### [Logic]
#### [MODIFY] [remote_config_orchestrator.dart](file:///Users/uswer/StudioProjects/app-remote-config/lib/src/logic/remote_config_orchestrator.dart) (from remote_config_core.dart)
#### [MODIFY] [review_controller.dart](file:///Users/uswer/StudioProjects/app-remote-config/lib/src/logic/review_controller.dart) (from src/review/review_controller.dart)

### [Domain]
#### [MODIFY] [review_decision_engine.dart](file:///Users/uswer/StudioProjects/app-remote-config/lib/src/domain/logic/review_decision_engine.dart) (from src/review/domain/review_decision_engine.dart)
#### [NEW] [Entities organization] (Grouped under domain/entities)

### [Data]
#### [MODIFY] [review_repository_impl.dart](file:///Users/uswer/StudioProjects/app-remote-config/lib/src/data/repositories/review_repository_impl.dart)
#### [MODIFY] [review_local_datasource.dart](file:///Users/uswer/StudioProjects/app-remote-config/lib/src/data/datasources/review_local_datasource.dart)

### [Facade]
#### [MODIFY] [app_remote_config.dart](file:///Users/uswer/StudioProjects/app-remote-config/lib/src/app_remote_config.dart) (renamed and polished)

## Verification Plan

### Automated Tests
- `flutter test` to ensure existing logic remains sound.
- Update test import paths to match the new structure.

### Manual Verification
- Verify the `example` app still builds and runs correctly with the new structure.
