import 'package:equatable/equatable.dart';

/// Parameters for ConnectToServer use case
class ConnectToServerParams extends Equatable {
  final String serverUrl;

  const ConnectToServerParams({
    required this.serverUrl,
  });

  @override
  List<Object> get props => [serverUrl];
}

/// Parameters for SubscribeToRoute use case
class SubscribeToRouteParams extends Equatable {
  final String routeNo;

  const SubscribeToRouteParams({
    required this.routeNo,
  });

  @override
  List<Object> get props => [routeNo];
}

/// Parameters for UnsubscribeFromRoute use case
class UnsubscribeFromRouteParams extends Equatable {
  final String routeNo;

  const UnsubscribeFromRouteParams({
    required this.routeNo,
  });

  @override
  List<Object> get props => [routeNo];
}

/// Parameters for GetDriversForRoute use case
class GetDriversForRouteParams extends Equatable {
  final String routeNo;

  const GetDriversForRouteParams({
    required this.routeNo,
  });

  @override
  List<Object> get props => [routeNo];
}

/// Parameters for GetRoute use case
class GetRouteParams extends Equatable {
  final String routeNo;

  const GetRouteParams({
    required this.routeNo,
  });

  @override
  List<Object> get props => [routeNo];
}
