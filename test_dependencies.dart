import 'package:get_it/get_it.dart';
import 'lib/injection_container.dart';
import 'lib/domain/repositories/route_tracking_repository.dart';
import 'lib/data/repositories/route_tracking_repository_impl.dart';

void main() async {
  print('🧪 Testing dependency registration...');

  try {
    await configureDependencies();
    print('✅ Dependencies configured successfully');

    // Test getting repository implementation
    final repoImpl = getIt.get<RouteTrackingRepositoryImpl>();
    print('✅ RouteTrackingRepositoryImpl found: $repoImpl');

    // Test getting repository interface
    final repo = getIt.get<RouteTrackingRepository>();
    print('✅ RouteTrackingRepository found: $repo');
  } catch (e, stackTrace) {
    print('❌ Error: $e');
    print('Stack trace: $stackTrace');
  }
}
