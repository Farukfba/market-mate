import '../services/firestore_chat_service.dart';
import '../services/base64_image_service.dart';
import '../models/message_model.dart';
import 'dart:io';

/// Repository for chat operations
class ChatRepository {
  final FirestoreChatService _chatService;
  final Base64ImageService _imageService;

  ChatRepository({
    required FirestoreChatService chatService,
    required Base64ImageService imageService,
  })  : _chatService = chatService,
        _imageService = imageService;

  // ==================== CHAT OPERATIONS ====================

  /// Creates a new chat
  Future<String> createChat({
    required String taskId,
    required String customerId,
    required String agentId,
  }) async {
    try {
      return await _chatService.createChat(
        taskId: taskId,
        customerId: customerId,
        agentId: agentId,
      );
    } catch (e) {
      throw Exception('Failed to create chat: $e');
    }
  }

  /// Gets chat by task ID
  Future<ChatModel?> getChatByTaskId(String taskId) async {
    try {
      return await _chatService.getChatByTaskId(taskId);
    } catch (e) {
      throw Exception('Failed to get chat: $e');
    }
  }

  /// Streams chat by task ID
  Stream<ChatModel?> streamChatByTaskId(String taskId) {
    return _chatService.streamChatByTaskId(taskId);
  }

  /// Streams user's chats
  Stream<List<ChatModel>> streamUserChats(String userId) {
    return _chatService.streamUserChats(userId);
  }

  // ==================== MESSAGE OPERATIONS ====================

  /// Sends a text message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    try {
      await _chatService.sendMessage(
        chatId: chatId,
        senderId: senderId,
        text: text,
      );
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  /// Sends an image message
  Future<void> sendImageMessage({
    required String chatId,
    required String senderId,
    required File imageFile,
    String? caption,
  }) async {
    try {
      // Compress and encode image to base64
      final base64Image = await _imageService.compressChatImage(imageFile);
      
      // Create data URL format
      final imageUrl = 'data:image/jpeg;base64,$base64Image';

      // Send message with base64 image URL
      await _chatService.sendImageMessage(
        chatId: chatId,
        senderId: senderId,
        imageUrl: imageUrl,
        caption: caption,
      );
    } catch (e) {
      throw Exception('Failed to send image: $e');
    }
  }

  /// Sends a location message
  Future<void> sendLocationMessage({
    required String chatId,
    required String senderId,
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    try {
      await _chatService.sendLocationMessage(
        chatId: chatId,
        senderId: senderId,
        latitude: latitude,
        longitude: longitude,
        address: address,
      );
    } catch (e) {
      throw Exception('Failed to send location: $e');
    }
  }

  /// Streams messages for a chat
  Stream<List<MessageModel>> streamMessages(String chatId) {
    return _chatService.streamMessages(chatId);
  }

  /// Marks messages as read
  Future<void> markMessagesAsRead({
    required String chatId,
    required String userId,
  }) async {
    try {
      await _chatService.markMessagesAsRead(
        chatId: chatId,
        userId: userId,
      );
    } catch (e) {
      throw Exception('Failed to mark messages as read: $e');
    }
  }

  /// Deletes a message
  Future<void> deleteMessage(String chatId, String messageId) async {
    try {
      await _chatService.deleteMessage(chatId, messageId);
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }

  /// Deletes entire chat
  Future<void> deleteChat(String chatId) async {
    try {
      await _chatService.deleteChat(chatId);
    } catch (e) {
      throw Exception('Failed to delete chat: $e');
    }
  }

  // ==================== UTILITY OPERATIONS ====================

  /// Gets unread message count for user
  Future<int> getUnreadCount(String userId) async {
    try {
      return await _chatService.getUnreadCount(userId);
    } catch (e) {
      return 0;
    }
  }

  /// Streams total unread count for user
  Stream<int> streamUnreadCount(String userId) {
    return _chatService.streamUnreadCount(userId);
  }
}
