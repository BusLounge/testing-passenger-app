import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/route_tracking_repository.dart';
import 'usecase_params.dart';

/// Use case for subscribing to a specific route
@injectable
class SubscribeToRoute implements UseCase<void, SubscribeToRouteParams> {
  final RouteTrackingRepository repository;

  const SubscribeToRoute(this.repository);

  @override
  Future<Either<Failure, void>> call(SubscribeToRouteParams params) async {
    return await repository.subscribeToRoute(params.routeNo);
  }
}
