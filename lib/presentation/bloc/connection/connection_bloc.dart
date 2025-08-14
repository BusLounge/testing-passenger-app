import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/connection_status.dart';
import '../../../domain/entities/route_location.dart';
import '../../../domain/usecases/connect_to_server.dart';
import '../../../domain/usecases/disconnect_from_server.dart';
import '../../../domain/usecases/get_stream_updates.dart';
import '../../../domain/usecases/usecase_params.dart';
import '../../../core/usecases/usecase.dart';
import '../../../core/utils/logger.dart';

part 'connection_event.dart';
part 'connection_state.dart';

/// BLoC for managing WebSocket connection lifecycle and real-time updates
///
/// Handles connecting/disconnecting from WebSocket server, monitoring
/// connection status, and streaming location updates.
@injectable
class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  final ConnectToServer _connectToServer;
  final DisconnectFromServer _disconnectFromServer;
  final GetLocationUpdates _getLocationUpdates;
  final GetConnectionStatusUpdates _getConnectionStatusUpdates;
  final AppLogger _logger;

  StreamSubscription<ConnectionStatus>? _connectionSubscription;
  StreamSubscription<RouteLocation>? _locationSubscription;

  ConnectionBloc({
    required ConnectToServer connectToServer,
    required DisconnectFromServer disconnectFromServer,
    required GetLocationUpdates getLocationUpdates,
    required GetConnectionStatusUpdates getConnectionStatusUpdates,
    required AppLogger logger,
  })  : _connectToServer = connectToServer,
        _disconnectFromServer = disconnectFromServer,
        _getLocationUpdates = getLocationUpdates,
        _getConnectionStatusUpdates = getConnectionStatusUpdates,
        _logger = logger,
        super(const ConnectionInitial()) {
    on<ConnectRequested>(_onConnectRequested);
    on<DisconnectRequested>(_onDisconnectRequested);
    on<ConnectionStatusChanged>(_onConnectionStatusChanged);
    on<LocationUpdateReceived>(_onLocationUpdateReceived);
    on<ConnectionRetryRequested>(_onConnectionRetryRequested);
  }

  /// Handle connection request
  Future<void> _onConnectRequested(
    ConnectRequested event,
    Emitter<ConnectionState> emit,
  ) async {
    _logger.info('Starting connection to: ${event.serverUrl}');
    emit(ConnectionConnecting(serverUrl: event.serverUrl));

    try {
      // Cancel existing subscriptions
      await _cancelSubscriptions();

      final connectResult = await _connectToServer(
        ConnectToServerParams(serverUrl: event.serverUrl),
      );

      connectResult.fold(
        (failure) {
          _logger.error('Connection failed: ${failure.message}');
          emit(ConnectionError(
            message: failure.message,
            serverUrl: event.serverUrl,
          ));
        },
        (connectionStream) {
          _logger.info('Connection successful, setting up stream listeners');
          emit(ConnectionConnected(
            serverUrl: event.serverUrl,
            connectedAt: DateTime.now(),
          ));
          _setupStreamListeners();
        },
      );
    } catch (e) {
      _logger.error('Unexpected error during connection: $e');
      emit(ConnectionError(
        message: 'Unexpected error: $e',
        serverUrl: event.serverUrl,
      ));
    }
  }

  /// Handle disconnection request
  Future<void> _onDisconnectRequested(
    DisconnectRequested event,
    Emitter<ConnectionState> emit,
  ) async {
    _logger.info('Stopping connection');
    emit(const ConnectionDisconnecting());

    try {
      // Cancel stream subscriptions
      await _cancelSubscriptions();

      // Disconnect from server
      final disconnectResult = await _disconnectFromServer(const NoParams());

      disconnectResult.fold(
        (failure) {
          _logger.error('Disconnect failed: ${failure.message}');
          emit(ConnectionError(
            message: failure.message,
            serverUrl: state.serverUrl ?? 'unknown',
          ));
        },
        (_) {
          _logger.info('Successfully disconnected');
          emit(const ConnectionDisconnected());
        },
      );
    } catch (e) {
      _logger.error('Unexpected error during disconnection: $e');
      emit(ConnectionError(
        message: 'Disconnect error: $e',
        serverUrl: state.serverUrl ?? 'unknown',
      ));
    }
  }

  /// Handle received connection status changes
  void _onConnectionStatusChanged(
    ConnectionStatusChanged event,
    Emitter<ConnectionState> emit,
  ) {
    _logger.debug('Connection status update: ${event.connectionStatus}');

    switch (event.connectionStatus.isConnected) {
      case true:
        if (state is! ConnectionConnected) {
          emit(ConnectionConnected(
            serverUrl: state.serverUrl ?? 'unknown',
            connectedAt: event.connectionStatus.timestamp,
          ));
        }
        break;
      case false:
        emit(const ConnectionDisconnected());
        break;
    }
  }

  /// Handle received location updates
  void _onLocationUpdateReceived(
    LocationUpdateReceived event,
    Emitter<ConnectionState> emit,
  ) {
    _logger.debug(
        'Location update: ${event.location.routeNo} - ${event.location.driverName}');

    // Update state with new location data if connected
    if (state is ConnectionConnected) {
      final currentState = state as ConnectionConnected;
      emit(currentState.copyWith(
        lastLocationUpdate: event.location,
        lastUpdateAt: event.location.timestamp,
      ));
    }
  }

  /// Handle connection retry request
  void _onConnectionRetryRequested(
    ConnectionRetryRequested event,
    Emitter<ConnectionState> emit,
  ) {
    _logger.info('Retrying connection to: ${event.serverUrl}');
    add(ConnectRequested(serverUrl: event.serverUrl));
  }

  /// Set up stream listeners for connection and location updates
  void _setupStreamListeners() {
    // Listen to connection status updates
    try {
      final connectionStream = _getConnectionStatusUpdates();
      _connectionSubscription = connectionStream.listen(
        (status) => add(ConnectionStatusChanged(status)),
        onError: (error) {
          _logger.error('Connection stream error: $error');
          add(const DisconnectRequested());
        },
      );
    } catch (e) {
      _logger.error('Failed to get connection stream: $e');
    }

    // Listen to location updates
    try {
      final locationStream = _getLocationUpdates();
      _locationSubscription = locationStream.listen(
        (location) => add(LocationUpdateReceived(location)),
        onError: (error) {
          _logger.error('Location stream error: $error');
        },
      );
    } catch (e) {
      _logger.error('Failed to get location stream: $e');
    }
  }

  /// Cancel active stream subscriptions
  Future<void> _cancelSubscriptions() async {
    await _connectionSubscription?.cancel();
    await _locationSubscription?.cancel();
    _connectionSubscription = null;
    _locationSubscription = null;
  }

  @override
  Future<void> close() async {
    _logger.info('Closing ConnectionBloc');
    await _cancelSubscriptions();
    return super.close();
  }
}
