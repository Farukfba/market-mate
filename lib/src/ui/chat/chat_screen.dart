import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/models/message_model.dart';
import '../../data/models/request_model.dart';
import '../../data/service_locator.dart';
import 'package:timeago/timeago.dart' as timeago;

class ChatScreen extends StatefulWidget {
  final RequestModel request;
  final String currentUserId;
  final String currentUserRole;

  const ChatScreen({
    Key? key,
    required this.request,
    required this.currentUserId,
    required this.currentUserRole,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final DatabaseReference _messagesRef =
      FirebaseDatabase.instance.ref('messages');

  List<MessageModel> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _markMessagesAsRead();
  }

  void _loadMessages() {
    _messagesRef.child(widget.request.requestId).onValue.listen((event) {
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final messagesList = <Map<String, dynamic>>[];

        data.forEach((key, value) {
          final msgData = Map<String, dynamic>.from(value as Map);
          msgData['messageId'] = key;
          messagesList.add(msgData);
        });

        // Sort by timestamp
        messagesList.sort(
            (a, b) => (a['timestamp'] as int).compareTo(b['timestamp'] as int));

        setState(() {
          _messages = messagesList.map((msg) {
            return MessageModel.fromJson(msg, msg['messageId'] as String);
          }).toList();
          _isLoading = false;
        });

        // Scroll to bottom
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      } else {
        setState(() {
          _messages = [];
          _isLoading = false;
        });
      }
    });
  }

  void _markMessagesAsRead() {
    // Mark all messages from the other user as read
    _messagesRef.child(widget.request.requestId).once().then((event) {
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        data.forEach((key, value) {
          final msg = Map<String, dynamic>.from(value as Map);
          if (msg['senderId'] != widget.currentUserId && msg['read'] == false) {
            _messagesRef
                .child(widget.request.requestId)
                .child(key)
                .update({'read': true});
          }
        });
      }
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    try {
      final messageRef = _messagesRef.child(widget.request.requestId).push();
      final messageText = _messageController.text.trim();
      final messageData = {
        'senderId': widget.currentUserId,
        'text': messageText,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'type': 'text',
        'read': false,
      };

      await messageRef.set(messageData);
      _messageController.clear();

      // Determine recipient ID (agent or customer)
      final recipientId = widget.currentUserRole == 'customer'
          ? widget.request.assignedAgentId
          : widget.request.customerId;

      // Send notification to recipient
      if (recipientId != null) {
        try {
          // Get sender name from service locator (we'll need to fetch it)
          final currentUser = await ServiceLocator()
              .realtimeService
              .getUser(widget.currentUserId);
          final senderName = currentUser?.name ?? 'Someone';

          await ServiceLocator().notificationHelper.sendNewMessageNotification(
                recipientUserId: recipientId,
                senderName: senderName,
                messageText: messageText,
                requestId: widget.request.requestId,
              );
        } catch (e) {
          print('🟡 Failed to send notification: $e');
          // Don't block the message sending if notification fails
        }
      }
    } catch (e) {
      print('🔴 Error sending message: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final otherUserRole =
        widget.currentUserRole == 'customer' ? 'Agent' : 'Customer';

    return Scaffold(
      appBar: AppBar(
        title: Text('Chat with $otherUserRole'),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone),
            onPressed: () {
              // TODO: Implement call
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Request Info Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(
                  color: AppColors.border,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.local_shipping, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.request.itemDescription,
                    style: AppTextStyles.body2.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.request.status.toUpperCase(),
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Messages List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: 64,
                              color: AppColors.textSecondary.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No messages yet',
                              style: AppTextStyles.body1.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start the conversation',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final isMe = message.senderId == widget.currentUserId;
                          final showTimestamp = index == 0 ||
                              (message.timestamp -
                                      _messages[index - 1].timestamp >
                                  300000); // 5 minutes

                          return _MessageBubble(
                            message: message,
                            isMe: isMe,
                            showTimestamp: showTimestamp,
                          );
                        },
                      ),
          ),

          // Quick Messages (optional)
          if (widget.currentUserRole == 'agent')
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.border),
                ),
              ),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _QuickMessageChip(
                    label: 'On my way',
                    onTap: () {
                      _messageController.text = 'On my way to pickup location';
                      _sendMessage();
                    },
                  ),
                  _QuickMessageChip(
                    label: 'Arrived',
                    onTap: () {
                      _messageController.text = 'I have arrived';
                      _sendMessage();
                    },
                  ),
                  _QuickMessageChip(
                    label: '5 mins away',
                    onTap: () {
                      _messageController.text =
                          'I am about 5 minutes away from you';
                      _sendMessage();
                    },
                  ),
                  _QuickMessageChip(
                    label: 'Call me',
                    onTap: () {
                      _messageController.text = 'Please call me';
                      _sendMessage();
                    },
                  ),
                ],
              ),
            ),

          // Message Input
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (widget.request.status) {
      case 'assigned':
        return AppColors.info;
      case 'in_progress':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final bool showTimestamp;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.showTimestamp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (showTimestamp)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: Text(
                timeago.format(
                  DateTime.fromMillisecondsSinceEpoch(message.timestamp),
                ),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: isMe ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: AppTextStyles.body2.copyWith(
                  color: isMe ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    TimeOfDay.fromDateTime(
                      DateTime.fromMillisecondsSinceEpoch(message.timestamp),
                    ).format(context),
                    style: AppTextStyles.caption.copyWith(
                      color: isMe
                          ? Colors.white.withOpacity(0.7)
                          : AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    Icon(
                      message.read ? Icons.done_all : Icons.done,
                      size: 14,
                      color: message.read
                          ? Colors.blue.shade200
                          : Colors.white.withOpacity(0.7),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickMessageChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickMessageChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ActionChip(
        label: Text(label),
        onPressed: onTap,
        backgroundColor: AppColors.surface,
        labelStyle: AppTextStyles.caption.copyWith(
          color: AppColors.primary,
        ),
      ),
    );
  }
}
