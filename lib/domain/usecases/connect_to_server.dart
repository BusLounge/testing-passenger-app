import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/connection_status.dart';
import '../repositories/route_tracking_repository.dart';
import 'usecase_params.dart';

/// Use case for connecting to the server
@injectable
class ConnectToServer
    implements UseCase<Stream<ConnectionStatus>, ConnectToServerParams> {
  final RouteTrackingRepository repository;

  const ConnectToServer(this.repository);

  @override
  Future<Either<Failure, Stream<ConnectionStatus>>> call(
      ConnectToServerParams params) async {
    return await repository.connect(params.serverUrl);
  }
}
