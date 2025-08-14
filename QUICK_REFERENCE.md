# Passenger App Architecture - Quick Reference Guide

## 🏗️ Architecture Overview

This app follows **Clean Architecture** principles with clear separation between:
- **Domain Layer**: Business logic and entities
- **Data Layer**: Data sources and repositories  
- **Presentation Layer**: UI and state management

## 📁 Folder Structure Quick Reference

```
lib/
├── core/                    # 🔧 Shared utilities & constants
├── data/                    # 💾 External data handling
├── domain/                  # 🧠 Business logic & rules
├── presentation/           # 🎨 UI & state management
└── injection_container.dart # 💉 Dependency injection
```

## 🔄 Data Flow

```
UI Widget → BLoC → UseCase → Repository → DataSource → External API/WebSocket
                ↑                                    ↓
            State Updates ←←←← Entity ←←←← Model ←←←←
```

## 🎯 Key Design Patterns

### 1. **BLoC Pattern** (State Management)
```dart
// Event → BLoC → State
Widget sends Event → BLoC processes → Emits new State → Widget rebuilds
```

### 2. **Repository Pattern** (Data Access)
```dart
// Abstract interface in domain, concrete implementation in data layer
abstract class RouteTrackingRepository {
  Future<Either<Failure, Stream<ConnectionStatus>>> connect(String url);
}
```

### 3. **Use Case Pattern** (Business Logic)
```dart
// Single responsibility principle - one use case per business operation
class ConnectToServer implements UseCase<Stream<ConnectionStatus>, String> {
  Future<Either<Failure, Stream<ConnectionStatus>>> call(String serverUrl);
}
```

## 🧩 Layer Dependencies

### ✅ Allowed Dependencies
- **Presentation** → **Domain**
- **Data** → **Domain**  
- **Domain** → **Core**
- **Any** → **Core**

### ❌ Forbidden Dependencies
- **Domain** → **Data**
- **Domain** → **Presentation**
- **Data** → **Presentation**

## 🚀 Getting Started

### 1. Run Code Generation
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### 2. Initialize Dependencies
```dart
// In main.dart
await configureDependencies();
```

### 3. Access Services
```dart
// Get dependency from container
final bloc = getIt<ConnectionBloc>();
```

## 🔄 State Management Flow

### BLoC Events & States
```dart
// 1. User Action
onPressed: () => context.read<ConnectionBloc>().add(
  ConnectionStarted('http://server.com')
);

// 2. BLoC Processing
class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  Future<void> _onConnectionStarted(event, emit) async {
    emit(const ConnectionState.connecting());
    // ... business logic
    emit(const ConnectionState.connected());
  }
}

// 3. UI Update
BlocBuilder<ConnectionBloc, ConnectionState>(
  builder: (context, state) => state.when(
    connecting: () => CircularProgressIndicator(),
    connected: () => Text('Connected!'),
    error: (msg) => Text('Error: $msg'),
  ),
)
```

## 📱 Common UI Patterns

### 1. **BLoC Provider Setup**
```dart
MultiBlocProvider(
  providers: [
    BlocProvider<ConnectionBloc>(create: (context) => getIt<ConnectionBloc>()),
    BlocProvider<RouteTrackingBloc>(create: (context) => getIt<RouteTrackingBloc>()),
  ],
  child: HomePage(),
)
```

### 2. **Listening to BLoC States**
```dart
// For UI updates
BlocBuilder<MyBloc, MyState>(
  builder: (context, state) => Widget(),
)

// For side effects (navigation, snackbars, etc.)
BlocListener<MyBloc, MyState>(
  listener: (context, state) {
    if (state is ErrorState) {
      ScaffoldMessenger.of(context).showSnackBar(/*...*/);
    }
  },
  child: Widget(),
)

// For both
BlocConsumer<MyBloc, MyState>(
  listener: (context, state) { /*...*/ },
  builder: (context, state) => Widget(),
)
```

## 🧪 Testing Patterns

### 1. **Use Case Testing**
```dart
// test/domain/usecases/my_usecase_test.dart
void main() {
  late MyUseCase usecase;
  late MockRepository mockRepository;

  setUp(() {
    mockRepository = MockRepository();
    usecase = MyUseCase(mockRepository);
  });

  test('should return success when repository succeeds', () async {
    // Arrange
    when(mockRepository.getData()).thenAnswer((_) async => Right(data));
    
    // Act
    final result = await usecase(NoParams());
    
    // Assert
    expect(result, Right(data));
  });
}
```

### 2. **BLoC Testing**
```dart
// test/presentation/blocs/my_bloc_test.dart
blocTest<MyBloc, MyState>(
  'emits [loading, success] when successful',
  build: () {
    when(mockUseCase(any)).thenAnswer((_) async => Right(data));
    return MyBloc(useCase: mockUseCase);
  },
  act: (bloc) => bloc.add(MyEvent()),
  expect: () => [
    const MyState.loading(),
    MyState.success(data),
  ],
);
```

### 3. **Widget Testing**
```dart
testWidgets('displays data when loaded', (tester) async {
  await tester.pumpWidget(
    BlocProvider<MyBloc>.value(
      value: mockBloc,
      child: MaterialApp(home: MyWidget()),
    ),
  );

  expect(find.text('Expected Text'), findsOneWidget);
});
```

## 🔧 Common Development Tasks

### Adding a New Feature
1. **Create Entity** in `domain/entities/`
2. **Create Use Case** in `domain/usecases/`
3. **Create Repository Interface** in `domain/repositories/`
4. **Create Data Model** in `data/models/`
5. **Implement Repository** in `data/repositories/`
6. **Create BLoC** in `presentation/blocs/`
7. **Create UI** in `presentation/pages/` or `presentation/widgets/`
8. **Register Dependencies** in `injection_container.dart`
9. **Write Tests** for all layers

### Adding a New Data Source
1. **Create DataSource Interface** in `data/datasources/`
2. **Implement DataSource** with error handling
3. **Update Repository Implementation** to use new data source
4. **Register in Dependency Container**

### Adding a New UseCase
1. **Create UseCase Class** extending base UseCase
2. **Define Parameters** if needed
3. **Implement Business Logic** with proper error handling
4. **Register in Dependency Container**
5. **Add to BLoC** if UI interaction needed

## 🐛 Debugging Tips

### 1. **BLoC State Issues**
- Use BLoC Observer to log all events and states
- Check if events are being dispatched correctly
- Verify state transitions in BLoC logic

### 2. **Dependency Injection Issues**
- Ensure all dependencies are registered in container
- Check for circular dependencies
- Verify singleton vs factory registrations

### 3. **Data Flow Issues**
- Add logging at each layer boundary
- Use Either<Failure, Success> pattern for error tracking
- Check model serialization/deserialization

## 📊 Performance Best Practices

### 1. **Widget Optimization**
- Use `const` constructors where possible
- Implement `Equatable` for BLoC events and states
- Use `BlocBuilder` instead of `BlocConsumer` when only building UI

### 2. **Memory Management**
- Always dispose StreamControllers and StreamSubscriptions
- Use weak references for callbacks
- Implement proper cleanup in BLoC close() method

### 3. **State Management**
- Keep BLoC states immutable
- Use `freezed` for state classes
- Emit new states only when data actually changes

## 🔒 Error Handling

### 1. **Repository Level**
```dart
try {
  final data = await dataSource.getData();
  return Right(data.toDomain());
} on ServerException catch (e) {
  return Left(ServerFailure(e.message));
} on ConnectionException catch (e) {
  return Left(ConnectionFailure(e.message));
}
```

### 2. **BLoC Level**
```dart
final result = await useCase(params);
result.fold(
  (failure) => emit(MyState.error(failure.message)),
  (data) => emit(MyState.success(data)),
);
```

### 3. **UI Level**
```dart
state.when(
  loading: () => CircularProgressIndicator(),
  success: (data) => DataWidget(data),
  error: (message) => ErrorWidget(message, onRetry: () => /*retry*/),
);
```

## 🚀 Quick Commands

```bash
# Generate code
flutter packages pub run build_runner build

# Run tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test
flutter test test/path/to/test_file.dart

# Clean build
flutter clean && flutter pub get

# Analyze code
flutter analyze

# Format code
dart format .
```

This quick reference provides essential patterns and practices for working with the clean architecture implementation.
