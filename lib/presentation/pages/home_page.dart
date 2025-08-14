import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../injection_container.dart';
import '../bloc/connection/connection_bloc.dart' as connection_bloc;
import '../bloc/route_subscription/route_subscription_bloc.dart';
import '../widgets/common/status_bar_widget.dart';
import '../widgets/common/connection_widget.dart';
import '../widgets/common/route_list_widget.dart';
import '../widgets/common/map_widget.dart';

/// Main home page of the passenger app with bottom navigation
///
/// Sets up BLoC providers and displays tabbed UI
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<connection_bloc.ConnectionBloc>(
          create: (context) => getIt<connection_bloc.ConnectionBloc>(),
        ),
        BlocProvider<RouteSubscriptionBloc>(
          create: (context) => getIt<RouteSubscriptionBloc>(),
        ),
      ],
      child: const HomePageView(),
    );
  }
}

/// The main view widget with bottom navigation
class HomePageView extends StatefulWidget {
  const HomePageView({super.key});

  @override
  State<HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<HomePageView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? 'Route Control' : 'Live Map'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 2,
        actions: [
          // Connection status indicator in app bar
          BlocBuilder<connection_bloc.ConnectionBloc,
              connection_bloc.ConnectionState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.isConnected ? Icons.wifi : Icons.wifi_off,
                      color: state.isConnected ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      state.isConnected ? 'Online' : 'Offline',
                      style: TextStyle(
                        color: state.isConnected ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          // Home Tab - Route controls and connection
          _HomeTab(),
          // Map Tab - Full screen map
          _MapTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
        ],
      ),
      floatingActionButton: BlocBuilder<connection_bloc.ConnectionBloc,
          connection_bloc.ConnectionState>(
        builder: (context, state) {
          return FloatingActionButton(
            onPressed: () {
              if (state.isConnected) {
                context.read<connection_bloc.ConnectionBloc>().add(
                      const connection_bloc.DisconnectRequested(),
                    );
              } else {
                context.read<connection_bloc.ConnectionBloc>().add(
                      const connection_bloc.ConnectRequested(
                        serverUrl: 'http://15.206.195.178:8080',
                      ),
                    );
              }
            },
            tooltip: state.isConnected ? 'Disconnect' : 'Connect',
            child: Icon(
              state.isConnected ? Icons.stop : Icons.play_arrow,
            ),
          );
        },
      ),
    );
  }
}

/// Home tab content - Connection controls and route selection
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // Status bar showing connection and subscription status
          const StatusBarWidget(),

          const SizedBox(height: 8),

          // Connection controls
          const ConnectionWidget(),

          const SizedBox(height: 8),

          // Route list and subscription controls with expanded view
          Container(
            constraints: const BoxConstraints(
              minHeight: 400, // Ensure minimum height for route list
            ),
            child: const RouteListWidget(),
          ),
        ],
      ),
    );
  }
}

/// Map tab content - Full screen map
class _MapTab extends StatelessWidget {
  const _MapTab();

  @override
  Widget build(BuildContext context) {
    return const MapWidget();
  }
}
