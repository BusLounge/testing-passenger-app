import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/driver.dart';
import '../repositories/route_tracking_repository.dart';
import 'usecase_params.dart';

/// Use case for getting drivers for a specific route
@injectable
class GetDriversForRoute
    implements UseCase<List<Driver>, GetDriversForRouteParams> {
  final RouteTrackingRepository repository;

  const GetDriversForRoute(this.repository);

  @override
  Future<Either<Failure, List<Driver>>> call(
      GetDriversForRouteParams params) async {
    return await repository.getDriversForRoute(params.routeNo);
  }
}
