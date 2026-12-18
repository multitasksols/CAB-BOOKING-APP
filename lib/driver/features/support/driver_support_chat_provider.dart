import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

const String kDriverSupportSocketUrl = 'https://sydneysilvertaxicabs.com.au';

class DriverSupportMessage {
  final String text;
  final String senderId;
  final String time;
  final bool isDriver;

  const DriverSupportMessage({
    required this.text,
    required this.senderId,
    required this.time,
    required this.isDriver,
  });

  factory DriverSupportMessage.fromJson(Map<String, dynamic> json, String currentDriverId) {
    final sender = json['senderId']?.toString() ?? json['sender_id']?.toString() ?? '';
    final isDriverMsg = sender == currentDriverId || (sender.toLowerCase() != 'admin' && sender.isNotEmpty);
    return DriverSupportMessage(
      text: json['text']?.toString() ?? json['message']?.toString() ?? '',
      senderId: sender,
      time: json['timestamp']?.toString() ?? json['time']?.toString() ?? '',
      isDriver: isDriverMsg,
    );
  }
}

class DriverSupportChatState {
  final bool isConnected;
  final List<DriverSupportMessage> messages;

  const DriverSupportChatState({
    this.isConnected = false,
    this.messages = const [],
  });

  DriverSupportChatState copyWith({
    bool? isConnected,
    List<DriverSupportMessage>? messages,
  }) {
    return DriverSupportChatState(
      isConnected: isConnected ?? this.isConnected,
      messages: messages ?? this.messages,
    );
  }
}

class DriverSupportChatNotifier extends Notifier<DriverSupportChatState> {
  IO.Socket? _socket;
  String _activeDriverId = "driver_default";

  @override
  DriverSupportChatState build() {
    ref.onDispose(() {
      _socket?.dispose();
    });
    return const DriverSupportChatState();
  }

  void connect({required String driverId}) {
    if (driverId.isNotEmpty) {
      _activeDriverId = driverId;
    }

    if (_socket != null && _socket!.connected) return;

    final roomId = "support_$_activeDriverId";

    _socket = IO.io(
      kDriverSupportSocketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('✅ Driver Support socket connected to room: $roomId');
      state = state.copyWith(isConnected: true);

      // 1. Join Support Room: emit "chat:join"
      _socket!.emit("chat:join", {
        "bookingId": roomId,
        "userId": _activeDriverId,
      });
    });

    // 2. Receive Chat History: listen "chat:history"
    _socket!.on("chat:history", (data) {
      debugPrint('📜 Driver Support history received: $data');
      if (data is List) {
        final history = data
            .map((e) => DriverSupportMessage.fromJson(
                  Map<String, dynamic>.from(e as Map),
                  _activeDriverId,
                ))
            .toList();
        state = state.copyWith(messages: history);
      }
    });

    // 3. Receive Live Message: listen "chat:message"
    _socket!.on("chat:message", (data) {
      debugPrint('💬 Driver Support message received: $data');
      if (data is Map) {
        final msgData = Map<String, dynamic>.from(data);
        final msgMap = msgData['message'] is Map
            ? Map<String, dynamic>.from(msgData['message'] as Map)
            : msgData;
        final msg = DriverSupportMessage.fromJson(msgMap, _activeDriverId);

        // Prevent duplicate local echo
        final lastMsg = state.messages.isNotEmpty ? state.messages.last : null;
        final isSelfDuplicate = msg.isDriver &&
            lastMsg != null &&
            lastMsg.isDriver &&
            lastMsg.text == msg.text;

        if (!isSelfDuplicate) {
          state = state.copyWith(messages: [...state.messages, msg]);
        }
      }
    });

    _socket!.onDisconnect((_) {
      debugPrint('❌ Driver Support socket disconnected');
      state = state.copyWith(isConnected: false);
    });

    _socket!.onConnectError((err) {
      debugPrint('❌ Driver Support socket connect error: $err');
      state = state.copyWith(isConnected: false);
    });

    _socket!.connect();
  }

  void sendMessage(String text) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final roomId = "support_$_activeDriverId";
    final now = DateTime.now();
    final timeStr =
        "${now.hour % 12 == 0 ? 12 : now.hour % 12}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";

    final localMsg = DriverSupportMessage(
      text: cleanText,
      senderId: _activeDriverId,
      time: timeStr,
      isDriver: true,
    );

    // 1. Instantly append message to local state so it appears in UI chat UI!
    state = state.copyWith(messages: [...state.messages, localMsg]);

    // 2. Emit "chat:message" via socket to server
    if (_socket != null && _socket!.connected) {
      debugPrint('📤 Emitting support chat:message to $roomId: $cleanText');
      _socket!.emit("chat:message", {
        "bookingId": roomId,
        "message": {
          "text": cleanText,
          "senderId": _activeDriverId,
          "timestamp": timeStr,
        },
      });
    } else {
      debugPrint('⚠️ Socket not connected yet — message stashed in UI.');
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    state = const DriverSupportChatState();
  }
}

final driverSupportChatProvider =
    NotifierProvider<DriverSupportChatNotifier, DriverSupportChatState>(
  DriverSupportChatNotifier.new,
);
