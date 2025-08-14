import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/route.dart';
import '../../../domain/entities/subscription_status.dart';
import '../../../domain/usecases/get_active_routes.dart';
import '../../../domain/usecases/subscribe_to_route.dart';
import '../../../domain/usecases/unsubscribe_from_route.dart';
import '../../../domain/usecases/get_stream_updates.dart';
import '../../../domain/usecases/usecase_params.dart';
import '../../../core/usecases/usecase.dart';
import '../../../core/utils/logger.dart';

part 'route_subscription_event.dart';
part 'route_subscription_state.dart';

/// BLoC for managing route subscriptions and available routes
///
/// Handles subscribing/unsubscribing from routes, fetching available routes,
/// and monitoring subscription status changes.
@injectable
class RouteSubscriptionBloc
    extends Bloc<RouteSubscriptionEvent, RouteSubscriptionState> {
  final GetActiveRoutes _getActiveRoutes;
  final SubscribeToRoute _subscribeToRoute;
  final UnsubscribeFromRoute _unsubscribeFromRoute;
  final GetSubscriptionStatusUpdates _getSubscriptionStatus;

  RouteSubscriptionBloc(
    this._getActiveRoutes,
    this._subscribeToRoute,
    this._unsubscribeFromRoute,
    this._getSubscriptionStatus,
  ) : super(const RouteSubscriptionInitial()) {
    // Register event handlers
    on<LoadAvailableRoutesRequested>(_onLoadAvailableRoutesRequested);
    on<RouteSubscriptionRequested>(_onRouteSubscriptionRequested);
    on<RouteUnsubscriptionRequested>(_onRouteUnsubscriptionRequested);
    on<SubscriptionStatusChanged>(_onSubscriptionStatusChanged);

    // Start monitoring subscription status
    _startMonitoringSubscriptionStatus();
  }

  /// Handle loading available routes
  Future<void> _onLoadAvailableRoutesRequested(
    LoadAvailableRoutesRequested event,
    Emitter<RouteSubscriptionState> emit,
  ) async {
    emit(const RouteSubscriptionLoading());
    logger.info('Loading available routes...');

    final result = await _getActiveRoutes.call(const NoParams());

    result.fold(
      (failure) {
        logger.error('Failed to load routes: ${failure.message}');
        emit(RouteSubscriptionError(
          message: failure.message,
          routes: state.routes,
          subscribedRoutes: state.subscribedRoutes,
        ));
      },
      (routes) {
        logger.info('Successfully loaded ${routes.length} routes');
        emit(RouteSubscriptionLoaded(
          routes: routes,
          subscribedRoutes: state.subscribedRoutes,
        ));
      },
    );
  }

  /// Handle route subscription request
  Future<void> _onRouteSubscriptionRequested(
    RouteSubscriptionRequested event,
    Emitter<RouteSubscriptionState> emit,
  ) async {
    if (state.subscribedRoutes.contains(event.routeNo)) {
      logger.warning('Already subscribed to route: ${event.routeNo}');
      return;
    }

    emit(RouteSubscriptionProcessing(
      routes: state.routes,
      subscribedRoutes: state.subscribedRoutes,
      processingRoute: event.routeNo,
    ));

    logger.info('Subscribing to route: ${event.routeNo}');

    final result = await _subscribeToRoute.call(SubscribeToRouteParams(
      routeNo: event.routeNo,
    ));

    result.fold(
      (failure) {
        logger.error(
            'Failed to subscribe to route ${event.routeNo}: ${failure.message}');
        emit(RouteSubscriptionError(
          message:
              'Failed to subscribe to route ${event.routeNo}: ${failure.message}',
          routes: state.routes,
          subscribedRoutes: state.subscribedRoutes,
        ));
      },
      (_) {
        logger.info('Successfully subscribed to route: ${event.routeNo}');
        final updatedSubscriptions = Set<String>.from(state.subscribedRoutes)
          ..add(event.routeNo);

        emit(RouteSubscriptionLoaded(
          routes: state.routes,
          subscribedRoutes: updatedSubscriptions,
        ));
      },
    );
  }

  /// Handle route unsubscription request
  Future<void> _onRouteUnsubscriptionRequested(
    RouteUnsubscriptionRequested event,
    Emitter<RouteSubscriptionState> emit,
  ) async {
    if (!state.subscribedRoutes.contains(event.routeNo)) {
      logger.warning('Not subscribed to route: ${event.routeNo}');
      return;
    }

    emit(RouteSubscriptionProcessing(
      routes: state.routes,
      subscribedRoutes: state.subscribedRoutes,
      processingRoute: event.routeNo,
    ));

    logger.info('Unsubscribing from route: ${event.routeNo}');

    final result = await _unsubscribeFromRoute.call(UnsubscribeFromRouteParams(
      routeNo: event.routeNo,
    ));

    result.fold(
      (failure) {
        logger.error(
            'Failed to unsubscribe from route ${event.routeNo}: ${failure.message}');
        emit(RouteSubscriptionError(
          message:
              'Failed to unsubscribe from route ${event.routeNo}: ${failure.message}',
          routes: state.routes,
          subscribedRoutes: state.subscribedRoutes,
        ));
      },
      (_) {
        logger.info('Successfully unsubscribed from route: ${event.routeNo}');
        final updatedSubscriptions = Set<String>.from(state.subscribedRoutes)
          ..remove(event.routeNo);

        emit(RouteSubscriptionLoaded(
          routes: state.routes,
          subscribedRoutes: updatedSubscriptions,
        ));
      },
    );
  }

  /// Handle subscription status changes
  void _onSubscriptionStatusChanged(
    SubscriptionStatusChanged event,
    Emitter<RouteSubscriptionState> emit,
  ) {
    final status = event.subscriptionStatus;
    logger.debug(
        'Subscription status changed for route ${status.routeNo}: ${status.status}');

    Set<String> updatedSubscriptions = Set<String>.from(state.subscribedRoutes);

    // Update subscription status based on the received status
    if (status.status == 'subscribed' || status.status == 'active') {
      updatedSubscriptions.add(status.routeNo);
    } else if (status.status == 'unsubscribed' || status.status == 'inactive') {
      updatedSubscriptions.remove(status.routeNo);
    }

    // Only emit new state if subscriptions actually changed
    if (!updatedSubscriptions.isEqual(state.subscribedRoutes)) {
      emit(RouteSubscriptionLoaded(
        routes: state.routes,
        subscribedRoutes: updatedSubscriptions,
      ));
    }
  }

  /// Start monitoring subscription status changes
  void _startMonitoringSubscriptionStatus() {
    final subscriptionStatusStream = _getSubscriptionStatus.call();
    subscriptionStatusStream.listen(
      (status) {
        add(SubscriptionStatusChanged(status));
      },
      onError: (error) {
        logger.error('Subscription status stream error: $error');
      },
    );
  }

  @override
  Future<void> close() {
    logger.info('Closing RouteSubscriptionBloc');
    return super.close();
  }
}

/// Extension to compare sets for equality
extension SetEquality<T> on Set<T> {
  bool isEqual(Set<T> other) {
    if (length != other.length) return false;
    return every((element) => other.contains(element));
  }
}
