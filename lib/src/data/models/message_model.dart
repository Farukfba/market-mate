import 'package:equatable/equatable.dart';

/// Message model for chat functionality (Firebase Realtime Database)
class MessageModel extends Equatable {
  final String messageId;
  final String senderId;
  final String text;
  final int timestamp; // Milliseconds since epoch
  final String type; // 'text', 'image', 'location'
  final bool read;
  final String? imageUrl;
  final Map<String, dynamic>? locationData;

  const MessageModel({
    required this.messageId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.type,
    required this.read,
    this.imageUrl,
    this.locationData,
  });

  /// Creates a MessageModel from Realtime Database JSON
  factory MessageModel.fromJson(Map<String, dynamic> json, String messageId) {
    return MessageModel(
      messageId: messageId,
      senderId: json['senderId'] as String,
      text: json['text'] as String? ?? '',
      timestamp: json['timestamp'] as int,
      type: json['type'] as String? ?? 'text',
      read: json['read'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
      locationData: json['locationData'] as Map<String, dynamic>?,
    );
  }

  /// Converts MessageModel to Realtime Database JSON
  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'text': text,
      'timestamp': timestamp,
      'type': type,
      'read': read,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (locationData != null) 'locationData': locationData,
    };
  }

  /// Creates a copy of this MessageModel with optional new values
  MessageModel copyWith({
    String? messageId,
    String? senderId,
    String? text,
    int? timestamp,
    String? type,
    bool? read,
    String? imageUrl,
    Map<String, dynamic>? locationData,
  }) {
    return MessageModel(
      messageId: messageId ?? this.messageId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      read: read ?? this.read,
      imageUrl: imageUrl ?? this.imageUrl,
      locationData: locationData ?? this.locationData,
    );
  }

  /// Checks if message is text type
  bool get isTextMessage => type == 'text';

  /// Checks if message is image type
  bool get isImageMessage => type == 'image';

  /// Checks if message is location type
  bool get isLocationMessage => type == 'location';

  @override
  List<Object?> get props => [
        messageId,
        senderId,
        text,
        timestamp,
        type,
        read,
        imageUrl,
        locationData,
      ];

  @override
  String toString() {
    return 'MessageModel(messageId: $messageId, senderId: $senderId, type: $type, read: $read)';
  }
}

/// Chat model representing a conversation
class ChatModel extends Equatable {
  final String chatId;
  final List<String> participants;
  final String taskId;
  final String? lastMessage;
  final int? lastMessageTime; // Milliseconds since epoch
  final Map<String, int> unreadCount;

  const ChatModel({
    required this.chatId,
    required this.participants,
    required this.taskId,
    this.lastMessage,
    this.lastMessageTime,
    required this.unreadCount,
  });

  /// Creates a ChatModel from Realtime Database JSON
  factory ChatModel.fromJson(Map<String, dynamic> json, String chatId) {
    return ChatModel(
      chatId: chatId,
      participants: (json['participants'] as List<dynamic>).cast<String>(),
      taskId: json['taskId'] as String,
      lastMessage: json['lastMessage'] as String?,
      lastMessageTime: json['lastMessageTime'] as int?,
      unreadCount: (json['unreadCount'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, value as int),
          ) ??
          {},
    );
  }

  /// Converts ChatModel to Realtime Database JSON
  Map<String, dynamic> toJson() {
    return {
      'participants': participants,
      'taskId': taskId,
      if (lastMessage != null) 'lastMessage': lastMessage,
      if (lastMessageTime != null) 'lastMessageTime': lastMessageTime,
      'unreadCount': unreadCount,
    };
  }

  /// Creates a copy of this ChatModel with optional new values
  ChatModel copyWith({
    String? chatId,
    List<String>? participants,
    String? taskId,
    String? lastMessage,
    int? lastMessageTime,
    Map<String, int>? unreadCount,
  }) {
    return ChatModel(
      chatId: chatId ?? this.chatId,
      participants: participants ?? this.participants,
      taskId: taskId ?? this.taskId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  /// Gets unread count for a specific user
  int getUnreadCount(String userId) {
    return unreadCount[userId] ?? 0;
  }

  @override
  List<Object?> get props => [
        chatId,
        participants,
        taskId,
        lastMessage,
        lastMessageTime,
        unreadCount,
      ];

  @override
  String toString() {
    return 'ChatModel(chatId: $chatId, taskId: $taskId, participants: $participants)';
  }
}
