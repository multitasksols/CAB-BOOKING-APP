import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../auth/auth_provider.dart';

const String kSupportSocketUrl = 'https://sydneysilvertaxicabs.com.au';
const String _guestIdKey = 'support_guest_id';

/// A single support-chat message, matching the backend JSON contract:
/// { "id", "text", "senderId", "senderName", "timestamp" }.
/// Admin messages use senderId == "admin".
class SupportChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final String timestamp;
  final bool delivered;

  const SupportChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.timestamp,
    this.delivered = false,
  });

  factory SupportChatMessage.fromJson(Map<String, dynamic> json) {
    return SupportChatMessage(
      id: json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
      delivered: json['delivered'] == true,
    );
  }

  SupportChatMessage copyWith({bool? delivered}) {
    return SupportChatMessage(
      id: id,
      text: text,
      senderId: senderId,
      senderName: senderName,
      timestamp: timestamp,
      delivered: delivered ?? this.delivered,
    );
  }

  bool get isAdmin => senderId == 'admin';

  /// Friendly HH:mm for the bubble; falls back to the raw value if it
  /// isn't a parseable ISO timestamp.
  String get displayTime {
    try {
      final dt = DateTime.parse(timestamp);
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return timestamp;
    }
  }
}

class SupportChatState {
  final bool isConnected;
  final List<SupportChatMessage> messages;

  const SupportChatState({this.isConnected = false, this.messages = const []});

  SupportChatState copyWith({
    bool? isConnected,
    List<SupportChatMessage>? messages,
  }) {
    return SupportChatState(
      isConnected: isConnected ?? this.isConnected,
      messages: messages ?? this.messages,
    );
  }
}

class SupportChatNotifier extends Notifier<SupportChatState> {
  io.Socket? _socket;
  String? _userId;
  String? _supportRoomId;

  @override
  SupportChatState build() {
    ref.onDispose(() {
      _socket?.dispose();
    });
    return const SupportChatState();
  }

  /// Logged-in users use their real id; guests get a persisted random
  /// 6-character id so their chat history survives app restarts.
  Future<String> _resolveUserId() async {
    final authUserId = ref.read(authProvider).userId;
    if (authUserId != null && authUserId.isNotEmpty) {
      return authUserId;
    }

    final prefs = await SharedPreferences.getInstance();
    var guestId = prefs.getString(_guestIdKey);
    if (guestId == null || guestId.isEmpty) {
      const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final rand = Random();
      guestId = List.generate(
        6,
        (_) => chars[rand.nextInt(chars.length)],
      ).join();
      await prefs.setString(_guestIdKey, guestId);
    }
    return guestId;
  }

  Future<void> connect() async {
    if (_socket != null && _socket!.connected) return;

    _userId = await _resolveUserId();
    _supportRoomId = 'support_$_userId';

    _socket = io.io(
      kSupportSocketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('✅ Support chat socket connected');
      state = state.copyWith(isConnected: true);
      _socket!.emit('chat:join', {
        'bookingId': _supportRoomId,
        'userId': _userId,
      });
    });

    _socket!.on('chat:history', (data) {
      debugPrint('📜 Support chat history received');
      if (data is List) {
        final history = data
            .map(
              (e) => SupportChatMessage.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList();
        state = state.copyWith(messages: history);
      }
    });

    _socket!.on('chat:message', (data) {
      debugPrint('💬 New support chat message');
      if (data is Map) {
        final message = SupportChatMessage.fromJson(
          Map<String, dynamic>.from(data),
        );
        // The server echoes our own message back. If we already have a
        // pending (optimistic) message with the same id, mark it delivered
        // instead of adding a duplicate.
        final idx = state.messages.indexWhere((m) => m.id == message.id);
        if (idx != -1) {
          final updated = state.messages[idx].copyWith(delivered: true);
          final list = [...state.messages];
          list[idx] = updated;
          state = state.copyWith(messages: list);
          return;
        }
        state = state.copyWith(messages: [...state.messages, message]);
      }
    });

    _socket!.onDisconnect((_) {
      debugPrint('❌ Support chat socket disconnected');
      state = state.copyWith(isConnected: false);
    });

    _socket!.onConnectError((err) {
      debugPrint('❌ Support chat socket connect error: $err');
      state = state.copyWith(isConnected: false);
    });

    _socket!.connect();
  }

  void sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (_socket == null || !_socket!.connected || _userId == null) {
      debugPrint('⚠️ Cannot send — support socket not connected');
      return;
    }

    final userName = ref.read(authProvider).userName;
    final senderName = (userName != null && userName.isNotEmpty)
        ? userName
        : 'Guest Passenger';

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final timestamp = DateTime.now().toIso8601String();

    // Optimistically append so the user sees their message immediately.
    state = state.copyWith(
      messages: [
        ...state.messages,
        SupportChatMessage(
          id: id,
          text: trimmed,
          senderId: _userId!,
          senderName: senderName,
          timestamp: timestamp,
          delivered: false,
        ),
      ],
    );

    _socket!.emit('chat:message', {
      'bookingId': _supportRoomId,
      'message': {
        'id': id,
        'text': trimmed,
        'senderId': _userId,
        'senderName': senderName,
        'timestamp': timestamp,
      },
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    state = const SupportChatState();
  }
}

final supportChatProvider =
    NotifierProvider<SupportChatNotifier, SupportChatState>(
      SupportChatNotifier.new,
    );
