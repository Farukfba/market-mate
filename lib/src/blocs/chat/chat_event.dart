import 'package:equatable/equatable.dart';
import '../../data/models/message_model.dart';
import 'dart:io';

/// Chat events
abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatCreate extends ChatEvent {
  final String taskId;
  final String customerId;
  final String agentId;

  const ChatCreate({
    required this.taskId,
    required this.customerId,
    required this.agentId,
  });

  @override
  List<Object?> get props => [taskId, customerId, agentId];
}

class ChatLoadByTaskId extends ChatEvent {
  final String taskId;

  const ChatLoadByTaskId(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class ChatLoadUserChats extends ChatEvent {
  final String userId;

  const ChatLoadUserChats(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ChatLoadMessages extends ChatEvent {
  final String chatId;

  const ChatLoadMessages(this.chatId);

  @override
  List<Object?> get props => [chatId];
}

class ChatSendTextMessage extends ChatEvent {
  final String chatId;
  final String senderId;
  final String text;

  const ChatSendTextMessage({
    required this.chatId,
    required this.senderId,
    required this.text,
  });

  @override
  List<Object?> get props => [chatId, senderId, text];
}

class ChatSendImageMessage extends ChatEvent {
  final String chatId;
  final String senderId;
  final File imageFile;
  final String? caption;

  const ChatSendImageMessage({
    required this.chatId,
    required this.senderId,
    required this.imageFile,
    this.caption,
  });

  @override
  List<Object?> get props => [chatId, senderId, imageFile, caption];
}

class ChatSendLocationMessage extends ChatEvent {
  final String chatId;
  final String senderId;
  final double latitude;
  final double longitude;
  final String? address;

  const ChatSendLocationMessage({
    required this.chatId,
    required this.senderId,
    required this.latitude,
    required this.longitude,
    this.address,
  });

  @override
  List<Object?> get props => [chatId, senderId, latitude, longitude, address];
}

class ChatMarkAsRead extends ChatEvent {
  final String chatId;
  final String userId;

  const ChatMarkAsRead(this.chatId, this.userId);

  @override
  List<Object?> get props => [chatId, userId];
}

class ChatDeleteMessage extends ChatEvent {
  final String chatId;
  final String messageId;

  const ChatDeleteMessage(this.chatId, this.messageId);

  @override
  List<Object?> get props => [chatId, messageId];
}

class ChatDelete extends ChatEvent {
  final String chatId;

  const ChatDelete(this.chatId);

  @override
  List<Object?> get props => [chatId];
}

/// Chat states
abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {
  const ChatInitial();
}

class ChatLoading extends ChatState {
  const ChatLoading();
}

class ChatCreated extends ChatState {
  final String chatId;

  const ChatCreated(this.chatId);

  @override
  List<Object?> get props => [chatId];
}

class ChatLoaded extends ChatState {
  final ChatModel chat;

  const ChatLoaded(this.chat);

  @override
  List<Object?> get props => [chat];
}

class ChatListLoaded extends ChatState {
  final List<ChatModel> chats;

  const ChatListLoaded(this.chats);

  @override
  List<Object?> get props => [chats];
}

class ChatMessagesLoaded extends ChatState {
  final List<MessageModel> messages;

  const ChatMessagesLoaded(this.messages);

  @override
  List<Object?> get props => [messages];
}

class ChatMessageSent extends ChatState {
  const ChatMessageSent();
}

class ChatMarkedAsRead extends ChatState {
  const ChatMarkedAsRead();
}

class ChatMessageDeleted extends ChatState {
  const ChatMessageDeleted();
}

class ChatDeleted extends ChatState {
  const ChatDeleted();
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}
