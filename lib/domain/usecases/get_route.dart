import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/route.dart';
import '../repositories/route_tracking_repository.dart';
import 'usecase_params.dart';

/// Use case for getting a specific route by route number
@injectable
class GetRoute implements UseCase<Route?, GetRouteParams> {
  final RouteTrackingRepository repository;

  const GetRoute(this.repository);

  @override
  Future<Either<Failure, Route?>> call(GetRouteParams params) async {
    return await repository.getRoute(params.routeNo);
  }
}
