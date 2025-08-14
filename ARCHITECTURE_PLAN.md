# Passenger App Architecture Restructuring Plan

## Current Architecture Issues

### Analysis of Existing Code
The current passenger app has several architectural problems:

1. **God Class/Widget**: The `_PassengerHomePageState` class handles everything:
   - UI rendering
   - Business logic
   - Data management
   - WebSocket connection handling
   - State management
   - Timer management

2. **Tight Coupling**: Components are tightly coupled making testing and maintenance difficult

3. **No Separation of Concerns**: Business logic, UI, and data layer are all mixed together

4. **Hardcoded Values**: Server URLs, route numbers, and other configurations are hardcoded

5. **Poor State Management**: Using basic `setState()` for complex state updates

6. **No Error Handling**: Minimal error handling and recovery mechanisms

7. **No Testing Structure**: Current structure makes unit testing extremely difficult

## Proposed Clean Architecture Structure

### Architecture Layers

```
lib/
├── core/                          # Core utilities and constants
│   ├── constants/
│   │   ├── app_constants.dart     # App-wide constants
│   │   ├── api_constants.dart     # API endpoints and configurations
│   │   └── route_constants.dart   # Route configurations
│   ├── errors/
│   │   ├── exceptions.dart        # Custom exceptions
│   │   └── failures.dart          # Failure classes
│   ├── network/
│   │   └── connection_checker.dart # Network connectivity checking
│   ├── utils/
│   │   ├── logger.dart            # Logging utility
│   │   ├── date_utils.dart        # Date formatting utilities
│   │   └── map_utils.dart         # Map-related utilities
│   └── extensions/
│       ├── datetime_extension.dart
│       └── latlng_extension.dart
├── data/                          # Data layer
│   ├── datasources/
│   │   ├── websocket_datasource.dart    # WebSocket implementation
│   │   └── local_datasource.dart        # Local storage if needed
│   ├── models/
│   │   ├── route_location_model.dart    # Data models
│   │   ├── connection_status_model.dart
│   │   └── subscription_status_model.dart
│   └── repositories/
│       └── route_tracking_repository_impl.dart # Repository implementation
├── domain/                        # Domain layer
│   ├── entities/
│   │   ├── route_location.dart    # Domain entities
│   │   ├── driver.dart
│   │   ├── route.dart
│   │   └── connection_status.dart
│   ├── repositories/
│   │   └── route_tracking_repository.dart # Repository interface
│   └── usecases/
│       ├── connect_to_server.dart
│       ├── subscribe_to_route.dart
│       ├── get_active_drivers.dart
│       ├── track_driver_status.dart
│       └── manage_route_subscriptions.dart
├── presentation/                  # Presentation layer
│   ├── blocs/                     # BLoC pattern for state management
│   │   ├── connection/
│   │   │   ├── connection_bloc.dart
│   │   │   ├── connection_event.dart
│   │   │   └── connection_state.dart
│   │   ├── route_tracking/
│   │   │   ├── route_tracking_bloc.dart
│   │   │   ├── route_tracking_event.dart
│   │   │   └── route_tracking_state.dart
│   │   └── map/
│   │       ├── map_bloc.dart
│   │       ├── map_event.dart
│   │       └── map_state.dart
│   ├── pages/
│   │   ├── home_page.dart         # Main page
│   │   ├── route_selection_page.dart
│   │   └── driver_details_page.dart
│   ├── widgets/                   # Reusable UI components
│   │   ├── common/
│   │   │   ├── status_bar.dart
│   │   │   ├── loading_widget.dart
│   │   │   └── error_widget.dart
│   │   ├── map/
│   │   │   ├── bus_tracker_map.dart
│   │   │   ├── driver_marker.dart
│   │   │   └── map_controls.dart
│   │   ├── driver_list/
│   │   │   ├── driver_list_panel.dart
│   │   │   ├── driver_card.dart
│   │   │   └── route_status_card.dart
│   │   └── dialogs/
│   │       ├── route_selection_dialog.dart
│   │       └── route_status_dialog.dart
│   └── theme/
│       ├── app_theme.dart
│       ├── colors.dart
│       └── text_styles.dart
├── injection_container.dart       # Dependency injection
└── main.dart                      # App entry point
```

## Technology Stack Updates

### State Management
- **Current**: `setState()` (Poor for complex state)
- **Proposed**: `flutter_bloc` for predictable state management

### Dependency Injection
- **Current**: Direct instantiation (Tight coupling)
- **Proposed**: `get_it` for dependency injection

### Data Models
- **Current**: Simple classes with manual JSON parsing
- **Proposed**: `json_annotation` and `json_serializable` for robust serialization

### Error Handling
- **Current**: Basic try-catch
- **Proposed**: `dartz` for functional error handling with Either<Failure, Success>

### Logging
- **Current**: print statements
- **Proposed**: `logger` package for structured logging

### Testing
- **Current**: None
- **Proposed**: Full test coverage with `mockito` for mocking

## Implementation Phases

### Phase 1: Foundation Setup (Day 1-2)
1. Create folder structure
2. Set up dependency injection container
3. Create core utilities and constants
4. Set up logging system
5. Create base error handling classes

### Phase 2: Data Layer (Day 2-3)
1. Create domain entities
2. Implement data models with JSON serialization
3. Create repository interfaces
4. Implement WebSocket data source
5. Implement repository implementation

### Phase 3: Domain Layer (Day 3-4)
1. Create use cases for all business operations
2. Define repository contracts
3. Implement business logic validation
4. Create domain-specific exceptions

### Phase 4: State Management (Day 4-5)
1. Implement BLoC pattern for all features
2. Create events and states for each BLoC
3. Handle complex state transitions
4. Implement proper error state handling

### Phase 5: UI Refactoring (Day 5-7)
1. Break down the monolithic widget into smaller components
2. Create reusable widgets
3. Implement proper theme system
4. Add proper loading and error states
5. Improve user experience with better animations

### Phase 6: Testing & Documentation (Day 7-8)
1. Write unit tests for all use cases
2. Write widget tests for UI components
3. Write integration tests for critical flows
4. Create comprehensive documentation
5. Add code coverage reporting

## Key Benefits of New Architecture

### 1. Maintainability
- **Separation of Concerns**: Each layer has a single responsibility
- **Modular Design**: Features can be modified independently
- **Clean Dependencies**: Higher-level modules don't depend on lower-level ones

### 2. Testability
- **Unit Testing**: Each component can be tested in isolation
- **Mocking**: Interfaces allow easy mocking for testing
- **Coverage**: Full test coverage possible with the new structure

### 3. Scalability
- **Feature Addition**: New features can be added without affecting existing code
- **Team Development**: Multiple developers can work on different layers simultaneously
- **Code Reuse**: Common components can be reused across features

### 4. Reliability
- **Error Handling**: Proper error propagation and handling
- **State Management**: Predictable state changes with BLoC pattern
- **Type Safety**: Strong typing throughout the application

### 5. Performance
- **Efficient Rebuilds**: BLoC ensures only necessary widgets rebuild
- **Memory Management**: Proper disposal of resources and streams
- **Optimized Rendering**: Separated UI components for better performance

## Configuration Management

### Environment Configuration
```dart
// config/app_config.dart
abstract class AppConfig {
  static const String serverUrl = String.fromEnvironment(
    'SERVER_URL', 
    defaultValue: 'http://65.1.92.174:8080'
  );
  
  static const List<String> predefinedRoutes = [
    '99', '240', 'EX01', '187'
  ];
  
  static const Duration driverOfflineThreshold = Duration(seconds: 30);
  static const Duration statusCheckInterval = Duration(seconds: 15);
}
```

## Error Handling Strategy

### Custom Exceptions
```dart
// core/errors/exceptions.dart
class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

class ConnectionException implements Exception {
  final String message;
  ConnectionException(this.message);
}

class CacheException implements Exception {
  final String message;
  CacheException(this.message);
}
```

### Failure Classes
```dart
// core/errors/failures.dart
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);
  
  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}

class ConnectionFailure extends Failure {
  const ConnectionFailure(String message) : super(message);
}
```

## State Management Architecture

### BLoC Pattern Implementation
Each feature will have its own BLoC:

1. **ConnectionBloc**: Manages WebSocket connection state
2. **RouteTrackingBloc**: Handles route subscriptions and driver locations
3. **MapBloc**: Manages map interactions and camera movements

### Event-Driven Architecture
- All user interactions trigger events
- BLoCs process events and emit new states
- UI rebuilds only when necessary based on state changes

## Migration Strategy

### Step-by-Step Migration
1. **Create new architecture alongside existing code**
2. **Migrate feature by feature**
3. **Maintain backward compatibility during transition**
4. **Remove old code once new implementation is verified**

### Risk Mitigation
- **Feature flags**: Toggle between old and new implementations
- **Gradual rollout**: Test new architecture with subset of users
- **Rollback plan**: Keep old code until new architecture is fully stable

## Success Metrics

### Code Quality
- **Cyclomatic Complexity**: Reduce from current high complexity to < 10 per method
- **Code Coverage**: Achieve 90%+ test coverage
- **Technical Debt**: Eliminate architectural debt

### Performance
- **App Startup Time**: Maintain or improve current performance
- **Memory Usage**: Optimize memory consumption
- **Battery Usage**: Minimize background processing impact

### Maintainability
- **Time to Add Feature**: Reduce from days to hours
- **Bug Fix Time**: Faster identification and resolution
- **Developer Onboarding**: New team members can contribute faster

This architecture plan provides a roadmap for transforming the current monolithic passenger app into a maintainable, testable, and scalable application following clean architecture principles.
