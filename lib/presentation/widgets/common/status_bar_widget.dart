import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/connection/connection_bloc.dart' as connection_bloc;
import '../../bloc/route_subscription/route_subscription_bloc.dart';

/// Widget that displays connection and subscription status
class StatusBarWidget extends StatelessWidget {
  const StatusBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        children: [
          // Connection status
          BlocBuilder<connection_bloc.ConnectionBloc,
              connection_bloc.ConnectionState>(
            builder: (context, connectionState) {
              final isConnected = connectionState.isConnected;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isConnected ? Icons.wifi : Icons.wifi_off,
                    color: isConnected ? Colors.green : Colors.red,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isConnected ? 'Connected' : 'Disconnected',
                    style: TextStyle(
                      color: isConnected ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(width: 16),

          // Subscription status
          BlocBuilder<RouteSubscriptionBloc, RouteSubscriptionState>(
            builder: (context, subscriptionState) {
              if (subscriptionState is RouteSubscriptionLoading) {
                return const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text('Loading routes...'),
                  ],
                );
              }

              if (subscriptionState is RouteSubscriptionLoaded) {
                final subscriptions = subscriptionState.subscribedRoutes;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      subscriptions.isNotEmpty
                          ? Icons.route
                          : Icons.route_outlined,
                      color:
                          subscriptions.isNotEmpty ? Colors.blue : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      subscriptions.isEmpty
                          ? 'No routes subscribed'
                          : '${subscriptions.length} route${subscriptions.length > 1 ? 's' : ''} subscribed',
                      style: TextStyle(
                        color: subscriptions.isNotEmpty
                            ? Colors.blue
                            : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }

              if (subscriptionState is RouteSubscriptionError) {
                return const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.orange,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Route error',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }

              // Initial state
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}
