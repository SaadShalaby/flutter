import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:ehnama3ak/core/storage/secure_token_storage.dart';

class SignalRService {
  static final SignalRService _instance = SignalRService._internal();
  factory SignalRService() => _instance;
  SignalRService._internal();

  HubConnection? _notificationHubConnection;
  HubConnection? _chatHubConnection;

  // Stream controllers for real-time events
  final _likeCountStreamController = StreamController<Map<String, dynamic>>.broadcast();
  final _postLikedStreamController = StreamController<Map<String, dynamic>>.broadcast();
  final _messagesReadStreamController = StreamController<String>.broadcast();
  final _unreadCountStreamController = StreamController<int>.broadcast();
  final _notificationCreatedStreamController = StreamController<Map<String, dynamic>>.broadcast();
  final _newMessageStreamController = StreamController<Map<String, dynamic>>.broadcast();

  // Expose streams
  Stream<Map<String, dynamic>> get likeCountStream => _likeCountStreamController.stream;
  Stream<Map<String, dynamic>> get postLikedStream => _postLikedStreamController.stream;
  Stream<String> get messagesReadStream => _messagesReadStreamController.stream;
  Stream<int> get unreadCountStream => _unreadCountStreamController.stream;
  Stream<Map<String, dynamic>> get notificationCreatedStream => _notificationCreatedStreamController.stream;
  Stream<Map<String, dynamic>> get newMessageStream => _newMessageStreamController.stream;

  final String _baseUrl = 'http://e7nama3ak.runasp.net';

  Future<void> initConnections(SecureTokenStorage tokenStorage) async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) return;

    // Initialize Notification Hub
    _notificationHubConnection = HubConnectionBuilder()
        .withUrl(
          '$_baseUrl/notificationHub',
          options: HttpConnectionOptions(
            accessTokenFactory: () async => token,
          ),
        )
        .withAutomaticReconnect()
        .build();

    // Initialize Chat Hub
    _chatHubConnection = HubConnectionBuilder()
        .withUrl(
          '$_baseUrl/chatHub',
          options: HttpConnectionOptions(
            accessTokenFactory: () async => token,
          ),
        )
        .withAutomaticReconnect()
        .build();

    _registerNotificationHubListeners();
    _registerChatHubListeners();

    try {
      await _notificationHubConnection?.start();
      await _chatHubConnection?.start();
      debugPrint('SignalR Hubs connected successfully.');
    } catch (e) {
      debugPrint('Error connecting to SignalR Hubs: $e');
    }
  }

  void _registerNotificationHubListeners() {
    _notificationHubConnection?.on('LikeCountUpdated', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        final data = arguments.first as Map<String, dynamic>;
        _likeCountStreamController.add(data);
      }
    });

    _notificationHubConnection?.on('PostLiked', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        final data = arguments.first as Map<String, dynamic>;
        _postLikedStreamController.add(data);
      }
    });

    _notificationHubConnection?.on('NotificationCreated', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        final data = arguments.first as Map<String, dynamic>;
        _notificationCreatedStreamController.add(data);
      }
    });
  }

  void _registerChatHubListeners() {
    _chatHubConnection?.on('MessagesRead', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        final chatId = arguments.first.toString();
        _messagesReadStreamController.add(chatId);
      }
    });

    _chatHubConnection?.on('UnreadCountUpdated', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        final count = arguments.first as int;
        _unreadCountStreamController.add(count);
      }
    });

    _chatHubConnection?.on('NewMessage', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        final data = arguments.first as Map<String, dynamic>;
        _newMessageStreamController.add(data);
      }
    });
  }

  Future<void> joinConversation(String conversationId) async {
    if (_chatHubConnection?.state == HubConnectionState.Connected) {
      await _chatHubConnection?.invoke('JoinConversation', args: [conversationId]);
    }
  }

  Future<void> leaveConversation(String conversationId) async {
    if (_chatHubConnection?.state == HubConnectionState.Connected) {
      await _chatHubConnection?.invoke('LeaveConversation', args: [conversationId]);
    }
  }

  Future<void> stopConnections() async {
    await _notificationHubConnection?.stop();
    await _chatHubConnection?.stop();
  }

  void dispose() {
    _likeCountStreamController.close();
    _postLikedStreamController.close();
    _messagesReadStreamController.close();
    _unreadCountStreamController.close();
    _notificationCreatedStreamController.close();
    _newMessageStreamController.close();
  }
}
