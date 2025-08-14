import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/connection/connection_bloc.dart' as connection_bloc;

/// Widget for connection controls and status display
class ConnectionWidget extends StatefulWidget {
  const ConnectionWidget({super.key});

  @override
  State<ConnectionWidget> createState() => _ConnectionWidgetState();
}

class _ConnectionWidgetState extends State<ConnectionWidget> {
  final _serverUrlController =
      TextEditingController(text: 'http://15.206.195.178:8080');

  @override
  void dispose() {
    _serverUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Server Connection',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // Server URL input
            TextField(
              controller: _serverUrlController,
              decoration: const InputDecoration(
                labelText: 'Server URL',
                hintText: 'http://15.206.195.178:8080',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
              keyboardType: TextInputType.url,
            ),

            const SizedBox(height: 16),

            // Connection controls and status
            BlocBuilder<connection_bloc.ConnectionBloc,
                connection_bloc.ConnectionState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Connection button
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: state
                                    is connection_bloc.ConnectionConnecting
                                ? null
                                : () {
                                    if (state.isConnected) {
                                      context
                                          .read<
                                              connection_bloc.ConnectionBloc>()
                                          .add(
                                            const connection_bloc
                                                .DisconnectRequested(),
                                          );
                                    } else {
                                      final url =
                                          _serverUrlController.text.trim();
                                      if (url.isNotEmpty) {
                                        context
                                            .read<
                                                connection_bloc
                                                .ConnectionBloc>()
                                            .add(
                                              connection_bloc.ConnectRequested(
                                                  serverUrl: url),
                                            );
                                      }
                                    }
                                  },
                            icon: Icon(
                              state.isConnected
                                  ? Icons.stop
                                  : state is connection_bloc
                                          .ConnectionConnecting
                                      ? Icons.hourglass_empty
                                      : Icons.play_arrow,
                            ),
                            label: Text(
                              state.isConnected
                                  ? 'Disconnect'
                                  : state is connection_bloc
                                          .ConnectionConnecting
                                      ? 'Connecting...'
                                      : 'Connect',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: state.isConnected
                                  ? Colors.red[400]
                                  : Colors.green[400],
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        if (state is connection_bloc.ConnectionError) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () {
                              final url = _serverUrlController.text.trim();
                              if (url.isNotEmpty) {
                                context
                                    .read<connection_bloc.ConnectionBloc>()
                                    .add(
                                      connection_bloc.ConnectionRetryRequested(
                                          serverUrl: url),
                                    );
                              }
                            },
                            icon: const Icon(Icons.refresh),
                            tooltip: 'Retry connection',
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Status message
                    _buildStatusMessage(state),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusMessage(connection_bloc.ConnectionState state) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (state is connection_bloc.ConnectionConnected) {
      statusColor = Colors.green;
      statusText = 'Connected to ${state.serverUrl}';
      statusIcon = Icons.check_circle;
    } else if (state is connection_bloc.ConnectionConnecting) {
      statusColor = Colors.blue;
      statusText = 'Connecting to ${state.serverUrl}...';
      statusIcon = Icons.hourglass_empty;
    } else if (state is connection_bloc.ConnectionError) {
      statusColor = Colors.red;
      statusText = 'Error: ${state.message}';
      statusIcon = Icons.error;
    } else if (state is connection_bloc.ConnectionDisconnecting) {
      statusColor = Colors.orange;
      statusText = 'Disconnecting...';
      statusIcon = Icons.hourglass_empty;
    } else {
      statusColor = Colors.grey;
      statusText = 'Not connected';
      statusIcon = Icons.cloud_off;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
