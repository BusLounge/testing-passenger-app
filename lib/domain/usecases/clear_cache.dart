import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/route_tracking_repository.dart';

/// Use case for clearing all cached data
@injectable
class ClearCache implements UseCase<void, NoParams> {
  final RouteTrackingRepository repository;

  const ClearCache(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.clearCache();
  }
}
