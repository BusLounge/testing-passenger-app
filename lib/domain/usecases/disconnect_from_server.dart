import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/route_tracking_repository.dart';

/// Use case for disconnecting from the server
@injectable
class DisconnectFromServer implements UseCase<void, NoParams> {
  final RouteTrackingRepository repository;

  const DisconnectFromServer(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.disconnect();
  }
}
