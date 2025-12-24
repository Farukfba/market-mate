import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

/// Firestore service for chat functionality
class FirestoreChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _chatsRef => _firestore.collection('chats');

  // ==================== CHAT OPERATIONS ====================

  /// Creates a new chat for a task
  Future<String> createChat({
    required String taskId,
    required String customerId,
    required String agentId,
  }) async {
    final chatDoc = _chatsRef.doc();
    final chatData = ChatModel(
      chatId: chatDoc.id,
      participants: [customerId, agentId],
      taskId: taskId,
      unreadCount: {customerId: 0, agentId: 0},
    );

    await chatDoc.set(chatData.toJson());
    return chatDoc.id;
  }

  /// Gets a chat by task ID
  Future<ChatModel?> getChatByTaskId(String taskId) async {
    final snapshot =
        await _chatsRef.where('taskId', isEqualTo: taskId).limit(1).get();

    if (snapshot.docs.isEmpty) return null;

    return ChatModel.fromJson(
      snapshot.docs.first.data() as Map<String, dynamic>,
      snapshot.docs.first.id,
    );
  }

  /// Streams a chat by task ID
  Stream<ChatModel?> streamChatByTaskId(String taskId) {
    return _chatsRef
        .where('taskId', isEqualTo: taskId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;

      return ChatModel.fromJson(
        snapshot.docs.first.data() as Map<String, dynamic>,
        snapshot.docs.first.id,
      );
    });
  }

  /// Gets user's chats
  Stream<List<ChatModel>> streamUserChats(String userId) {
    return _chatsRef
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatModel.fromJson(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    });
  }

  // ==================== MESSAGE OPERATIONS ====================

  /// Sends a text message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    final messageRef = _chatsRef.doc(chatId).collection('messages').doc();

    final message = MessageModel(
      messageId: messageRef.id,
      senderId: senderId,
      text: text,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      type: 'text',
      read: false,
    );

    await messageRef.set(message.toJson());

    // Update chat's last message
    await _updateChatLastMessage(
      chatId: chatId,
      lastMessage: text,
      senderId: senderId,
    );
  }

  /// Sends an image message
  Future<void> sendImageMessage({
    required String chatId,
    required String senderId,
    required String imageUrl,
    String? caption,
  }) async {
    final messageRef = _chatsRef.doc(chatId).collection('messages').doc();

    final message = MessageModel(
      messageId: messageRef.id,
      senderId: senderId,
      text: caption ?? '',
      timestamp: DateTime.now().millisecondsSinceEpoch,
      type: 'image',
      read: false,
      imageUrl: imageUrl,
    );

    await messageRef.set(message.toJson());

    // Update chat's last message
    await _updateChatLastMessage(
      chatId: chatId,
      lastMessage: '📷 Image',
      senderId: senderId,
    );
  }

  /// Sends a location message
  Future<void> sendLocationMessage({
    required String chatId,
    required String senderId,
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    final messageRef = _chatsRef.doc(chatId).collection('messages').doc();

    final message = MessageModel(
      messageId: messageRef.id,
      senderId: senderId,
      text: address ?? 'Location',
      timestamp: DateTime.now().millisecondsSinceEpoch,
      type: 'location',
      read: false,
      locationData: {
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
      },
    );

    await messageRef.set(message.toJson());

    // Update chat's last message
    await _updateChatLastMessage(
      chatId: chatId,
      lastMessage: '📍 Location',
      senderId: senderId,
    );
  }

  /// Streams messages for a chat
  Stream<List<MessageModel>> streamMessages(String chatId) {
    return _chatsRef
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromJson(
                doc.data(),
                doc.id,
              ))
          .toList();
    });
  }

  /// Marks messages as read
  Future<void> markMessagesAsRead({
    required String chatId,
    required String userId,
  }) async {
    final messagesSnapshot = await _chatsRef
        .doc(chatId)
        .collection('messages')
        .where('senderId', isNotEqualTo: userId)
        .where('read', isEqualTo: false)
        .get();

    final batch = _firestore.batch();

    for (final doc in messagesSnapshot.docs) {
      batch.update(doc.reference, {'read': true});
    }

    await batch.commit();

    // Reset unread count for this user
    await _chatsRef.doc(chatId).update({
      'unreadCount.$userId': 0,
    });
  }

  /// Updates chat's last message info
  Future<void> _updateChatLastMessage({
    required String chatId,
    required String lastMessage,
    required String senderId,
  }) async {
    // Get chat to find the other participant
    final chatDoc = await _chatsRef.doc(chatId).get();
    final chatData = chatDoc.data() as Map<String, dynamic>;
    final participants = (chatData['participants'] as List).cast<String>();
    final otherUserId = participants.firstWhere((id) => id != senderId);

    // Increment unread count for the recipient
    final currentUnreadCount = chatData['unreadCount'] as Map<String, dynamic>?;
    final otherUserUnread = (currentUnreadCount?[otherUserId] ?? 0) as int;

    await _chatsRef.doc(chatId).update({
      'lastMessage': lastMessage,
      'lastMessageTime': DateTime.now().millisecondsSinceEpoch,
      'unreadCount.$otherUserId': otherUserUnread + 1,
    });
  }

  /// Deletes a message
  Future<void> deleteMessage(String chatId, String messageId) async {
    await _chatsRef.doc(chatId).collection('messages').doc(messageId).delete();
  }

  /// Deletes entire chat
  Future<void> deleteChat(String chatId) async {
    // Delete all messages
    final messagesSnapshot =
        await _chatsRef.doc(chatId).collection('messages').get();

    final batch = _firestore.batch();

    for (final doc in messagesSnapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();

    // Delete chat document
    await _chatsRef.doc(chatId).delete();
  }

  // ==================== UTILITY OPERATIONS ====================

  /// Gets unread message count for user
  Future<int> getUnreadCount(String userId) async {
    final chatsSnapshot =
        await _chatsRef.where('participants', arrayContains: userId).get();

    int totalUnread = 0;
    for (final doc in chatsSnapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final unreadCount = data['unreadCount'] as Map<String, dynamic>?;
      totalUnread += (unreadCount?[userId] ?? 0) as int;
    }

    return totalUnread;
  }

  /// Streams total unread count for user
  Stream<int> streamUnreadCount(String userId) {
    return _chatsRef
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      int totalUnread = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final unreadCount = data['unreadCount'] as Map<String, dynamic>?;
        totalUnread += (unreadCount?[userId] ?? 0) as int;
      }
      return totalUnread;
    });
  }
}
