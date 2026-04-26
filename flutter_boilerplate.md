# Flutter Enterprise Boilerplate Specification (v1.0)

## 1. Overview
- **Architecture:** Clean Architecture (Feature-First)
- **State Management:** BLoC (Business Logic Component)
- **Dependency Injection:** GetIt (Service Locator)
- **Navigation:** GoRouter
- **Network:** Dio
- **Data Modeling:** Freezed & JSON Serializer

---

## 2. Directory Structure Blueprint
The agent must generate the following hierarchy. **Rules:** No feature may import from another feature's `data` or `presentation` layers.

```text
lib/
├── core/                # Core Framework (Shared/Infrastructure)
│   ├── di/              # GetIt Registry
│   ├── network/         # Dio Client & Interceptors
│   ├── error/           # Failure & Exception Classes
│   ├── theme/           # Design System
│   └── utils/           # Extension methods & Constants
├── shared/              # Shared Entities/Widgets (Cross-feature)
│   ├── domain/          # Global Entities
│   └── widgets/         # Common UI Components
├── features/            # Modular Business Domains
│   └── {{feature_name}}/
│       ├── data/        # Data Sources, Models (DTOs), Repo Impls
│       ├── domain/      # Entities, Repository Interfaces, UseCases
│       └── presentation/# BLoCs, Pages, Widgets
├── main.dart            # Entry point & DI Init
└── app.dart             # MaterialApp & Router Config 
```

## 3. Core Dependencies (pubspec.yaml)
Add the following to the project configuration:

```YAML
dependencies:
  flutter_bloc: ^8.1.0
  get_it: ^7.6.0
  dio: ^5.4.0
  go_router: ^13.0.0
  freezed_annotation: ^2.4.0
  json_annotation: ^4.8.0

dev_dependencies:
  build_runner: ^2.4.0
  freezed: ^2.4.0
  json_serializable: ^4.8.0
  very_good_analysis: ^5.1.0 # Strict Linting
  ```
## 4. Implementation Logic for AI Agents
### A. Initialization Sequence
1. Bootstrap: Run flutter create .

2. Infrastructure: Create lib/core/network/dio_client.dart with a pre-configured Dio instance including a PrettyDioLogger.

3. DI Setup: Create lib/core/di/injection.dart and initialize GetIt.instance.

### B. Feature Generation Protocol
When creating a feature (e.g., auth), the agent must:

1. Define a Domain Entity (Pure Dart class).

2. Define an Abstract Repository interface in domain/.

3. Create a Data Model (DTO) in data/models that extends/maps to the Entity.

4. Implement the repository in data/repositories/ using a Remote Data Source.

5. Implement the BLoC logic using the defined UseCases.

6. Register all the above in the GetIt locator.
 
## 5. Coding Standards
- Use constructor injection for all classes.

- All Data Models must use freezed for immutability.

- Use fpdart style Either<Failure, Entity> for Repository return types to handle errors gracefully.

- Ensure all controllers (Text, Scroll, Animation) are disposed of in their respective StatefulWidget or BLoC.