// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:passenger_app/core/network/network_info_impl.dart' as _i545;
import 'package:passenger_app/core/utils/logger.dart' as _i578;
import 'package:passenger_app/data/datasources/websocket_data_source.dart'
    as _i65;
import 'package:passenger_app/domain/repositories/route_tracking_repository.dart'
    as _i161;
import 'package:passenger_app/domain/usecases/clear_cache.dart' as _i971;
import 'package:passenger_app/domain/usecases/connect_to_server.dart' as _i620;
import 'package:passenger_app/domain/usecases/disconnect_from_server.dart'
    as _i910;
import 'package:passenger_app/domain/usecases/get_active_drivers.dart' as _i413;
import 'package:passenger_app/domain/usecases/get_active_routes.dart' as _i701;
import 'package:passenger_app/domain/usecases/get_drivers_for_route.dart'
    as _i988;
import 'package:passenger_app/domain/usecases/get_route.dart' as _i662;
import 'package:passenger_app/domain/usecases/get_status_info.dart' as _i350;
import 'package:passenger_app/domain/usecases/get_stream_updates.dart' as _i554;
import 'package:passenger_app/domain/usecases/subscribe_to_route.dart' as _i126;
import 'package:passenger_app/domain/usecases/unsubscribe_from_route.dart'
    as _i864;
import 'package:passenger_app/presentation/bloc/connection/connection_bloc.dart'
    as _i514;
import 'package:passenger_app/presentation/bloc/route_subscription/route_subscription_bloc.dart'
    as _i81;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.factory<_i578.AppLogger>(() => _i578.AppLogger());
    gh.factory<_i545.NetworkInfoInterface>(() => _i545.NetworkInfoImpl());
    gh.factory<_i65.WebSocketDataSource>(() => _i65.WebSocketDataSourceImpl());
    gh.factory<_i971.ClearCache>(
        () => _i971.ClearCache(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i620.ConnectToServer>(
        () => _i620.ConnectToServer(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i910.DisconnectFromServer>(
        () => _i910.DisconnectFromServer(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i413.GetActiveDrivers>(
        () => _i413.GetActiveDrivers(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i701.GetActiveRoutes>(
        () => _i701.GetActiveRoutes(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i988.GetDriversForRoute>(
        () => _i988.GetDriversForRoute(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i662.GetRoute>(
        () => _i662.GetRoute(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i350.IsConnected>(
        () => _i350.IsConnected(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i350.GetSubscribedRoutes>(
        () => _i350.GetSubscribedRoutes(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i554.GetLocationUpdates>(
        () => _i554.GetLocationUpdates(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i554.GetConnectionStatusUpdates>(() =>
        _i554.GetConnectionStatusUpdates(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i554.GetSubscriptionStatusUpdates>(() =>
        _i554.GetSubscriptionStatusUpdates(
            gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i126.SubscribeToRoute>(
        () => _i126.SubscribeToRoute(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i864.UnsubscribeFromRoute>(
        () => _i864.UnsubscribeFromRoute(gh<_i161.RouteTrackingRepository>()));
    gh.factory<_i81.RouteSubscriptionBloc>(() => _i81.RouteSubscriptionBloc(
          gh<_i701.GetActiveRoutes>(),
          gh<_i126.SubscribeToRoute>(),
          gh<_i864.UnsubscribeFromRoute>(),
          gh<_i554.GetSubscriptionStatusUpdates>(),
        ));
    gh.factory<_i514.ConnectionBloc>(() => _i514.ConnectionBloc(
          connectToServer: gh<_i620.ConnectToServer>(),
          disconnectFromServer: gh<_i910.DisconnectFromServer>(),
          getLocationUpdates: gh<_i554.GetLocationUpdates>(),
          getConnectionStatusUpdates: gh<_i554.GetConnectionStatusUpdates>(),
          logger: gh<_i578.AppLogger>(),
        ));
    return this;
  }
}
