import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../core/constants.dart';

enum WebSocketState { disconnected, connecting, connected, reconnecting }

class WebSocketService {
  WebSocketChannel? _channel;
  WebSocketState _state = WebSocketState.disconnected;
  Timer? _reconnectTimer;
  String? _token;
  StreamController<Map<String, dynamic>>? _messageController;
  bool _disposed = false;

  /// The current connection state.
  WebSocketState get state => _state;

  /// Stream of incoming JSON messages.
  Stream<Map<String, dynamic>>? get messages => _messageController?.stream;

  /// Connect to the WebSocket server with an authentication [token].
  Future<void> connect(String token) async {
    if (_state == WebSocketState.connecting ||
        _state == WebSocketState.connected) {
      return;
    }

    _token = token;
    _state = WebSocketState.connecting;
    _messageController ??= StreamController<Map<String, dynamic>>.broadcast();

    try {
      final uri = Uri.parse(
        'ws://10.0.2.2:3000/ws?token=$token',
      );
      _channel = WebSocketChannel.connect(uri);

      // Wait for the connection to open
      await _channel!.ready;

      _state = WebSocketState.connected;
      _reconnectTimer?.cancel();

      _channel!.stream.listen(
        (dynamic data) {
          try {
            final decoded = jsonDecode(data as String) as Map<String, dynamic>;
            _messageController?.add(decoded);
          } catch (_) {
            // Ignore non-JSON messages
          }
        },
        onError: (Object error) {
          _handleDisconnect();
        },
        onDone: () {
          _handleDisconnect();
        },
        cancelOnError: false,
      );
    } catch (e) {
      _handleDisconnect();
    }
  }

  /// Register a listener for incoming messages.
  void listen(void Function(Map<String, dynamic>) onMessage) {
    _messageController ??= StreamController<Map<String, dynamic>>.broadcast();
    _messageController!.stream.listen(onMessage);
  }

  /// Send a location update message over WebSocket.
  void sendLocation(Map<String, dynamic> data) {
    if (_state != WebSocketState.connected || _channel == null) return;

    final message = jsonEncode({
      'type': 'location:update',
      ...data,
    });
    _channel!.sink.add(message);
  }

  /// Disconnect from the WebSocket server.
  void disconnect() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
    _messageController?.close();
    _messageController = null;
    _state = WebSocketState.disconnected;
  }

  void _handleDisconnect() {
    if (_disposed) return;

    _channel = null;
    _state = WebSocketState.reconnecting;

    // Auto-reconnect after 3 seconds
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(AppConstants.websocketReconnectDelay, () {
      if (!_disposed && _token != null) {
        connect(_token!);
      }
    });
  }
}
