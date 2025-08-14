import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/driver.dart';
import '../repositories/route_tracking_repository.dart';

/// Use case for getting all active drivers
@injectable
class GetActiveDrivers implements UseCase<List<Driver>, NoParams> {
  final RouteTrackingRepository repository;

  const GetActiveDrivers(this.repository);

  @override
  Future<Either<Failure, List<Driver>>> call(NoParams params) async {
    return await repository.getActiveDrivers();
  }
}
