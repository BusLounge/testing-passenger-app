import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'core/utils/logger.dart';
import 'data/datasources/mqtt_remote_data_source.dart';
import 'data/repositories/route_tracking_repository_impl_real.dart';
import 'domain/repositories/route_tracking_repository.dart';
import 'domain/usecases/connect_to_server.dart';
import 'domain/usecases/disconnect_from_server.dart';
import 'domain/usecases/get_connection_status.dart';
import 'domain/usecases/get_location_updates.dart';
import 'domain/usecases/subscribe_to_route.dart';
import 'domain/usecases/unsubscribe_from_route.dart';
import 'presentation/bloc/connection/connection_bloc.dart';
import 'presentation/bloc/route_subscription/route_subscription_bloc.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  AppLogger.info("🏗️ Configuring dependencies...");

  // Register MQTT data source
  getIt.registerLazySingleton<MqttRemoteDataSource>(
    () => MqttRemoteDataSourceImpl(),
  );

  // Register repository
  getIt.registerLazySingleton<RouteTrackingRepository>(
    () => RouteTrackingRepositoryImpl(
      remoteDataSource: getIt<MqttRemoteDataSource>(),
    ),
  );

  // Register use cases
  getIt.registerLazySingleton(() => ConnectToServer(getIt()));
  getIt.registerLazySingleton(() => DisconnectFromServer(getIt()));
  getIt.registerLazySingleton(() => GetConnectionStatus(getIt()));
  getIt.registerLazySingleton(() => GetLocationUpdates(getIt()));
  getIt.registerLazySingleton(() => SubscribeToRoute(getIt()));
  getIt.registerLazySingleton(() => UnsubscribeFromRoute(getIt()));

  // Register BLoCs
  getIt.registerFactory(() => ConnectionBloc(
        connectToServer: getIt(),
        disconnectFromServer: getIt(),
        getConnectionStatus: getIt(),
        getLocationUpdates: getIt(),
      ));

  getIt.registerFactory(() => RouteSubscriptionBloc(
        repository: getIt(),
        subscribeToRoute: getIt(),
        unsubscribeFromRoute: getIt(),
      ));

  AppLogger.info(
      "✅ Real MQTT dependencies configured - connecting to actual server!");
}