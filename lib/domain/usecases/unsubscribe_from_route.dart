import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/route_tracking_repository.dart';
import 'usecase_params.dart';

/// Use case for unsubscribing from a specific route
@injectable
class UnsubscribeFromRoute
    implements UseCase<void, UnsubscribeFromRouteParams> {
  final RouteTrackingRepository repository;

  const UnsubscribeFromRoute(this.repository);

  @override
  Future<Either<Failure, void>> call(UnsubscribeFromRouteParams params) async {
    return await repository.unsubscribeFromRoute(params.routeNo);
  }
}
