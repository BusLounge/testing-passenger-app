import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/route_subscription/route_subscription_bloc.dart';
import '../../../domain/entities/route.dart' as domain_route;

/// Widget that displays available routes and handles subscriptions
class RouteListWidget extends StatelessWidget {
  const RouteListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // Don't expand unnecessarily
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Text(
                  'Available Routes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    context.read<RouteSubscriptionBloc>().add(
                          const LoadAvailableRoutesRequested(),
                        );
                  },
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh routes',
                ),
              ],
            ),
          ),
          // Remove Expanded and use flexible sizing
          Container(
            constraints: const BoxConstraints(
              maxHeight: 500, // Maximum height for route list
              minHeight: 200, // Minimum height for route list
            ),
            child: BlocBuilder<RouteSubscriptionBloc, RouteSubscriptionState>(
              builder: (context, state) {
                if (state is RouteSubscriptionInitial) {
                  return const Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.route, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('Tap refresh to load routes'),
                        ],
                      ),
                    ),
                  );
                }

                if (state is RouteSubscriptionLoading) {
                  return const Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Loading routes...'),
                        ],
                      ),
                    ),
                  );
                }

                if (state is RouteSubscriptionError) {
                  return Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${state.message}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              context.read<RouteSubscriptionBloc>().add(
                                    const LoadAvailableRoutesRequested(),
                                  );
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state is RouteSubscriptionLoaded) {
                  final routes = state.routes;
                  final subscribedRoutes = state.subscribedRoutes;

                  if (routes.isEmpty) {
                    return const Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.route_outlined,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No routes available'),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: routes.length,
                    shrinkWrap: true, // Allow ListView to size itself
                    itemBuilder: (context, index) {
                      final route = routes[index];
                      final isSubscribed =
                          subscribedRoutes.contains(route.number);

                      return RouteCard(
                        route: route,
                        isSubscribed: isSubscribed,
                        onToggleSubscription: (routeNo) {
                          if (isSubscribed) {
                            context.read<RouteSubscriptionBloc>().add(
                                  RouteUnsubscriptionRequested(
                                      routeNo: routeNo),
                                );
                          } else {
                            context.read<RouteSubscriptionBloc>().add(
                                  RouteSubscriptionRequested(routeNo: routeNo),
                                );
                          }
                        },
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual route card widget
class RouteCard extends StatelessWidget {
  final domain_route.Route route;
  final bool isSubscribed;
  final void Function(String routeNo) onToggleSubscription;

  const RouteCard({
    super.key,
    required this.route,
    required this.isSubscribed,
    required this.onToggleSubscription,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isSubscribed ? Colors.green : Colors.grey[300],
          child: Text(
            route.number,
            style: TextStyle(
              color: isSubscribed ? Colors.white : Colors.grey[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          route.name ?? route.number,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (route.description?.isNotEmpty == true) ...[
              const SizedBox(height: 4),
              Text(
                route.description!,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  isSubscribed ? 'Subscribed' : 'Not subscribed',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Switch(
          value: isSubscribed,
          onChanged: (_) => onToggleSubscription(route.number),
          activeColor: Colors.green,
        ),
        onTap: () => onToggleSubscription(route.number),
      ),
    );
  }
}
