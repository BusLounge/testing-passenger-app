# Passenger App Restructuring Implementation Checklist

## Phase 1: Foundation Setup ✅

### 1.1 Dependencies and Packages ✅
```yaml
# Add to pubspec.yaml
dependencies:
  # State Management
  flutter_bloc: ^8.1.3
  bloc: ^8.1.2
  
  # Dependency Injection
  get_it: ^7.6.4
  injectable: ^2.3.2
  
  # Functional Programming
  dartz: ^0.10.1
  
  # Data Serialization
  json_annotation: ^4.8.1
  freezed_annotation: ^2.4.1
  
  # Networking & Utils
  equatable: ^2.0.5
  logger: ^2.0.2+1
  connectivity_plus: ^5.0.2

dev_dependencies:
  # Code Generation
  json_serializable: ^6.7.1
  build_runner: ^2.4.7
  freezed: ^2.4.6
  injectable_generator: ^2.4.1
  
  # Testing
  mockito: ^5.4.2
  bloc_test: ^9.1.4
```

### 1.2 Core Structure Creation ✅
- [x] Create core folder structure
- [x] Set up constants files
- [x] Implement error handling classes
- [x] Create utility classes
- [x] Set up logging system

### 1.3 Dependency Injection Setup ✅
- [x] Configure get_it container
- [x] Create injection_container.dart
- [x] Set up injectable annotations

## Phase 2: Domain Layer Implementation ✅

### 2.1 Domain Entities ✅
- [x] RouteLocation entity
- [x] ConnectionStatus entity
- [x] SubscriptionStatus entity
- [x] Driver entity
- [x] Route entity

### 2.2 Repository Interface ✅
- [x] RouteTrackingRepository abstract class
- [x] All method signatures defined
- [x] Proper return types with Either<Failure, T>

### 2.3 Use Cases ✅
- [x] ConnectToServer use case
- [x] DisconnectFromServer use case
- [x] SubscribeToRoute use case
- [x] UnsubscribeFromRoute use case
- [x] GetActiveDrivers use case
- [x] GetDriversForRoute use case
- [x] GetActiveRoutes use case
- [x] GetRoute use case
- [x] ClearCache use case
- [x] GetLocationUpdates (stream)
- [x] GetConnectionStatusUpdates (stream)
- [x] GetSubscriptionStatusUpdates (stream)
- [x] IsConnected (synchronous)
- [x] GetSubscribedRoutes (synchronous)

### 2.4 Use Case Parameters ✅
- [x] ConnectToServerParams
- [x] SubscribeToRouteParams
- [x] UnsubscribeFromRouteParams
- [x] GetDriversForRouteParams
- [x] GetRouteParams
- [x] NoParams (from core/usecases)

### 2.2 Data Models
```dart
// data/models/route_location_model.dart
@JsonSerializable()
class RouteLocationModel extends RouteLocation {
  const RouteLocationModel({
    required String routeNo,
    required String driverId,
    required String driverName,
    required double latitude,
    required double longitude,
    required DateTime timestamp,
    String? messageType,
    double? speed,
    double? heading,
    double? accuracy,
  }) : super(
    routeNo: routeNo,
    driverId: driverId,
    driverName: driverName,
    latitude: latitude,
    longitude: longitude,
    timestamp: timestamp,
    messageType: messageType,
    speed: speed,
    heading: heading,
    accuracy: accuracy,
  );

  factory RouteLocationModel.fromJson(Map<String, dynamic> json) =>
      _$RouteLocationModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$RouteLocationModelToJson(this);
}
```

### 2.3 Repository Implementation
- [ ] Create repository interfaces
- [ ] Implement WebSocket data source
- [ ] Create repository implementation
- [ ] Add error handling and mapping

### 2.4 Data Layer Checklist
- [ ] RouteLocationModel with JSON serialization
- [ ] ConnectionStatusModel with JSON serialization
- [ ] SubscriptionStatusModel with JSON serialization
- [ ] WebSocketDataSource implementation
- [ ] RouteTrackingRepositoryImpl
- [ ] Proper error handling and mapping

## Phase 3: Domain Layer Implementation ✅

### 3.1 Use Cases Implementation

#### ConnectToServer UseCase
```dart
class ConnectToServer implements UseCase<Stream<ConnectionStatus>, ConnectToServerParams> {
  final RouteTrackingRepository repository;
  
  ConnectToServer(this.repository);
  
  @override
  Future<Either<Failure, Stream<ConnectionStatus>>> call(ConnectToServerParams params) async {
    return await repository.connect(params.serverUrl);
  }
}
```

#### SubscribeToRoute UseCase
```dart
class SubscribeToRoute implements UseCase<void, SubscribeToRouteParams> {
  final RouteTrackingRepository repository;
  
  SubscribeToRoute(this.repository);
  
  @override
  Future<Either<Failure, void>> call(SubscribeToRouteParams params) async {
    return await repository.subscribeToRoute(params.routeNo);
  }
}
```

### 3.2 Domain Layer Checklist
- [ ] ConnectToServer use case
- [ ] SubscribeToRoute use case
- [ ] UnsubscribeFromRoute use case
- [ ] GetActiveDrivers use case
- [ ] TrackDriverStatus use case
- [ ] ManageRouteSubscriptions use case
- [ ] Repository interfaces
- [ ] Domain entities
- [ ] Use case base class

## Phase 4: State Management Implementation ✅

### 4.1 Connection BLoC
```dart
// presentation/blocs/connection/connection_bloc.dart
class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  final ConnectToServer connectToServer;
  final Logger logger;
  
  ConnectionBloc({
    required this.connectToServer,
    required this.logger,
  }) : super(const ConnectionState.initial()) {
    on<ConnectionStarted>(_onConnectionStarted);
    on<ConnectionStatusReceived>(_onConnectionStatusReceived);
    on<ConnectionLost>(_onConnectionLost);
  }
  
  Future<void> _onConnectionStarted(
    ConnectionStarted event,
    Emitter<ConnectionState> emit,
  ) async {
    emit(const ConnectionState.connecting());
    
    final result = await connectToServer(
      ConnectToServerParams(serverUrl: event.serverUrl)
    );
    
    result.fold(
      (failure) => emit(ConnectionState.error(failure.message)),
      (stream) {
        emit(const ConnectionState.connected());
        // Subscribe to connection stream
      },
    );
  }
}
```

### 4.2 Route Tracking BLoC
```dart
// presentation/blocs/route_tracking/route_tracking_bloc.dart
class RouteTrackingBloc extends Bloc<RouteTrackingEvent, RouteTrackingState> {
  final SubscribeToRoute subscribeToRoute;
  final GetActiveDrivers getActiveDrivers;
  final Logger logger;
  
  RouteTrackingBloc({
    required this.subscribeToRoute,
    required this.getActiveDrivers,
    required this.logger,
  }) : super(const RouteTrackingState.initial());
}
```

### 4.3 Map BLoC
```dart
// presentation/blocs/map/map_bloc.dart
class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc() : super(const MapState.initial()) {
    on<MapCenterChanged>(_onMapCenterChanged);
    on<MapZoomChanged>(_onMapZoomChanged);
    on<DriverMarkerTapped>(_onDriverMarkerTapped);
  }
}
```

### 4.4 State Management Checklist
- [ ] ConnectionBloc with events and states
- [ ] RouteTrackingBloc with events and states
- [ ] MapBloc with events and states
- [ ] BLoC event classes
- [ ] BLoC state classes using freezed
- [ ] Stream subscriptions management
- [ ] Error state handling

## Phase 5: UI Layer Restructuring ✅

### 5.1 Pages Implementation

#### Home Page
```dart
// presentation/pages/home_page.dart
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConnectionBloc>(
          create: (context) => getIt<ConnectionBloc>(),
        ),
        BlocProvider<RouteTrackingBloc>(
          create: (context) => getIt<RouteTrackingBloc>(),
        ),
        BlocProvider<MapBloc>(
          create: (context) => getIt<MapBloc>(),
        ),
      ],
      child: const HomePageView(),
    );
  }
}
```

### 5.2 Widget Components

#### Status Bar Widget
```dart
// presentation/widgets/common/status_bar.dart
class StatusBar extends StatelessWidget {
  final bool isConnected;
  final String message;
  final VoidCallback? onRetry;

  const StatusBar({
    Key? key,
    required this.isConnected,
    required this.message,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green[100] : Colors.red[100],
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isConnected ? Icons.wifi : Icons.wifi_off,
            color: isConnected ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message),
          ),
          if (!isConnected && onRetry != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: onRetry,
            ),
        ],
      ),
    );
  }
}
```

#### Bus Tracker Map Widget
```dart
// presentation/widgets/map/bus_tracker_map.dart
class BusTrackerMap extends StatelessWidget {
  final MapController mapController;
  final List<RouteLocation> driverLocations;
  final Function(String) onDriverTap;

  const BusTrackerMap({
    Key? key,
    required this.mapController,
    required this.driverLocations,
    required this.onDriverTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: AppConstants.defaultMapCenter,
        initialZoom: AppConstants.defaultMapZoom,
        minZoom: 5.0,
        maxZoom: 18.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.passenger_app',
        ),
        MarkerLayer(
          markers: driverLocations.map((location) {
            return DriverMarker(
              location: location,
              onTap: () => onDriverTap(location.uniqueId),
            );
          }).toList(),
        ),
      ],
    );
  }
}
```

### 5.3 UI Layer Checklist
- [ ] HomePage with BLoC providers
- [ ] StatusBar widget component
- [ ] BusTrackerMap widget component
- [ ] DriverMarker widget component
- [ ] DriverListPanel widget component
- [ ] DriverCard widget component
- [ ] RouteSelectionDialog widget
- [ ] RouteStatusDialog widget
- [ ] Loading and error widgets
- [ ] Theme configuration

## Phase 6: Testing Implementation ✅

### 6.1 Unit Tests

#### Use Case Tests
```dart
// test/domain/usecases/connect_to_server_test.dart
void main() {
  late ConnectToServer usecase;
  late MockRouteTrackingRepository mockRepository;

  setUp(() {
    mockRepository = MockRouteTrackingRepository();
    usecase = ConnectToServer(mockRepository);
  });

  test('should connect to server successfully', () async {
    // Arrange
    const serverUrl = 'http://test-server.com';
    final connectionStream = Stream<ConnectionStatus>.empty();
    
    when(mockRepository.connect(serverUrl))
        .thenAnswer((_) async => Right(connectionStream));

    // Act
    final result = await usecase(
      ConnectToServerParams(serverUrl: serverUrl)
    );

    // Assert
    expect(result, Right(connectionStream));
    verify(mockRepository.connect(serverUrl));
    verifyNoMoreInteractions(mockRepository);
  });
}
```

#### BLoC Tests
```dart
// test/presentation/blocs/connection/connection_bloc_test.dart
void main() {
  late ConnectionBloc bloc;
  late MockConnectToServer mockConnectToServer;

  setUp(() {
    mockConnectToServer = MockConnectToServer();
    bloc = ConnectionBloc(connectToServer: mockConnectToServer);
  });

  blocTest<ConnectionBloc, ConnectionState>(
    'emits [connecting, connected] when connection is successful',
    build: () {
      when(mockConnectToServer(any))
          .thenAnswer((_) async => Right(Stream<ConnectionStatus>.empty()));
      return bloc;
    },
    act: (bloc) => bloc.add(const ConnectionStarted('http://test-server.com')),
    expect: () => [
      const ConnectionState.connecting(),
      const ConnectionState.connected(),
    ],
  );
}
```

### 6.2 Widget Tests
```dart
// test/presentation/widgets/status_bar_test.dart
void main() {
  testWidgets('StatusBar displays connected state correctly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StatusBar(
          isConnected: true,
          message: 'Connected to server',
        ),
      ),
    );

    expect(find.byIcon(Icons.wifi), findsOneWidget);
    expect(find.text('Connected to server'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsNothing);
  });
}
```

### 6.3 Integration Tests
```dart
// integration_test/app_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Complete app flow test', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Test app startup
    expect(find.text('Route Bus Tracker'), findsOneWidget);
    
    // Test connection flow
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    
    // Verify UI updates
    expect(find.text('Connecting to route-based service...'), findsOneWidget);
  });
}
```

### 6.4 Testing Checklist
- [ ] Unit tests for all use cases (90%+ coverage)
- [ ] Unit tests for repository implementations
- [ ] BLoC tests using bloc_test package
- [ ] Widget tests for all custom widgets
- [ ] Integration tests for critical user flows
- [ ] Mock implementations for external dependencies
- [ ] Test coverage reporting setup
- [ ] CI/CD test automation

## Phase 7: Documentation and Finalization ✅

### 7.1 Code Documentation
- [ ] Add comprehensive dartdoc comments
- [ ] Create README.md with setup instructions
- [ ] Document architecture decisions
- [ ] Create API documentation
- [ ] Add inline code comments for complex logic

### 7.2 Performance Optimization
- [ ] Optimize widget rebuilds
- [ ] Implement proper disposal of resources
- [ ] Add performance monitoring
- [ ] Memory leak detection and fixing
- [ ] Battery usage optimization

### 7.3 Error Handling Enhancement
- [ ] Comprehensive error logging
- [ ] User-friendly error messages
- [ ] Graceful degradation for network issues
- [ ] Retry mechanisms for failed operations
- [ ] Crash reporting integration

## Migration Execution Steps

### Step 1: Preparation
1. Create new branch for architecture migration
2. Set up new folder structure
3. Install required dependencies
4. Create core infrastructure

### Step 2: Layer-by-layer Migration
1. **Domain Layer**: Create entities and use cases
2. **Data Layer**: Implement repositories and data sources
3. **Presentation Layer**: Create BLoCs and refactor UI
4. **Testing Layer**: Add comprehensive test coverage

### Step 3: Feature Migration
1. **Connection Management**: Migrate WebSocket connection logic
2. **Route Tracking**: Migrate route subscription and tracking
3. **Map Display**: Migrate map rendering and interactions
4. **Driver Management**: Migrate driver status and display logic

### Step 4: Testing and Validation
1. Run all unit tests
2. Execute widget tests
3. Perform integration testing
4. Manual testing of all features
5. Performance testing

### Step 5: Deployment
1. Code review and approval
2. Merge to main branch
3. Deploy to staging environment
4. User acceptance testing
5. Production deployment

## Success Criteria

### Code Quality Metrics
- [ ] Cyclomatic complexity < 10 for all methods
- [ ] Test coverage > 90%
- [ ] Zero critical code smells
- [ ] All linting rules passing

### Performance Metrics
- [ ] App startup time < 3 seconds
- [ ] Memory usage < 100MB during normal operation
- [ ] Smooth 60fps UI performance
- [ ] Network request response time < 2 seconds

### Maintainability Metrics
- [ ] New feature implementation < 4 hours
- [ ] Bug fix time < 2 hours
- [ ] Code review time < 1 hour
- [ ] New developer onboarding < 1 day

This comprehensive checklist ensures systematic implementation of the clean architecture, maintaining quality and functionality throughout the migration process.
