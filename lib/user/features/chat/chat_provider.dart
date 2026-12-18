import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

const String kSocketUrl = 'https://sydneysilvertaxicabs.com.au';
// Note: pass the https(s) URL to socket_io_client — it upgrades to
// wss:// internally when transports: ['websocket'] is set.

class ChatMessage {
  final String senderId;
  final String text;
  final String timestamp;

  const ChatMessage({
    required this.senderId,
    required this.text,
    required this.timestamp,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final msgMap = json['message'] is Map ? Map<String, dynamic>.from(json['message']) : json;
    return ChatMessage(
      senderId: msgMap['senderId']?.toString() ?? msgMap['sender_id']?.toString() ?? '',
      text: msgMap['text']?.toString() ?? msgMap['message']?.toString() ?? '',
      timestamp: msgMap['timestamp']?.toString() ?? msgMap['time']?.toString() ?? '',
    );
  }
}

class ChatState {
  final bool isConnected;
  final List<ChatMessage> messages;

  const ChatState({this.isConnected = false, this.messages = const []});

  ChatState copyWith({bool? isConnected, List<ChatMessage>? messages}) {
    return ChatState(
      isConnected: isConnected ?? this.isConnected,
      messages: messages ?? this.messages,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  IO.Socket? _socket;

  @override
  ChatState build() {
    ref.onDispose(() {
      _socket?.dispose();
    });
    return const ChatState();
  }

  void connect({required String bookingId, required String userId}) {
    if (_socket != null && _socket!.connected) return;

    _socket = IO.io(
      kSocketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('✅ Chat socket connected to booking: $bookingId');
      state = state.copyWith(isConnected: true);
      _socket!.emit('chat:join', {'bookingId': bookingId, 'userId': userId});
    });

    _socket!.on('chat:history', (data) {
      debugPrint('📜 Chat history received: $data');
      if (data is List) {
        final history = data
            .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        state = state.copyWith(messages: history);
      }
    });

    _socket!.on('chat:message', (data) {
      debugPrint('💬 New chat message: $data');
      if (data is Map) {
        final message = ChatMessage.fromJson(Map<String, dynamic>.from(data));

        final lastMsg = state.messages.isNotEmpty ? state.messages.last : null;
        final isDuplicate = lastMsg != null &&
            lastMsg.senderId == message.senderId &&
            lastMsg.text == message.text;

        if (!isDuplicate) {
          state = state.copyWith(messages: [...state.messages, message]);
        }
      }
    });

    _socket!.onDisconnect((_) {
      debugPrint('❌ Chat socket disconnected');
      state = state.copyWith(isConnected: false);
    });

    _socket!.onConnectError((err) {
      debugPrint('❌ Chat socket connect error: $err');
      state = state.copyWith(isConnected: false);
    });

    _socket!.connect();
  }

  void sendMessage({
    required String bookingId,
    required String senderId,
    required String text,
  }) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final timestamp = '$hour:$minute $period';

    final localMsg = ChatMessage(
      senderId: senderId,
      text: cleanText,
      timestamp: timestamp,
    );

    // 1. Instantly append message to local UI state so it appears immediately!
    state = state.copyWith(messages: [...state.messages, localMsg]);

    // 2. Emit "chat:message" via socket to server
    if (_socket != null && _socket!.connected) {
      debugPrint('📤 Emitting chat:message to booking $bookingId: $cleanText');
      _socket!.emit('chat:message', {
        'bookingId': bookingId,
        'message': {
          'senderId': senderId,
          'text': cleanText,
          'timestamp': timestamp,
        },
      });
    } else {
      debugPrint('⚠️ Socket not connected yet — message stashed in local UI.');
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    state = const ChatState();
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);
