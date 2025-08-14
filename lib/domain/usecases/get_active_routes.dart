import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/route.dart';
import '../repositories/route_tracking_repository.dart';

/// Use case for getting all active routes
@injectable
class GetActiveRoutes implements UseCase<List<Route>, NoParams> {
  final RouteTrackingRepository repository;

  const GetActiveRoutes(this.repository);

  @override
  Future<Either<Failure, List<Route>>> call(NoParams params) async {
    return await repository.getActiveRoutes();
  }
}
