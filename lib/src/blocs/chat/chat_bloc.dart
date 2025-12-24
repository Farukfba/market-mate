import 'package:flutter_bloc/flutter_bloc.dart';
import 'chat_event.dart';
import '../../data/repositories/chat_repository.dart';

export 'chat_event.dart';

/// Chat BLoC
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _chatRepository;

  ChatBloc({
    required ChatRepository chatRepository,
  })  : _chatRepository = chatRepository,
        super(const ChatInitial()) {
    on<ChatCreate>(_onCreate);
    on<ChatLoadByTaskId>(_onLoadByTaskId);
    on<ChatLoadUserChats>(_onLoadUserChats);
    on<ChatLoadMessages>(_onLoadMessages);
    on<ChatSendTextMessage>(_onSendTextMessage);
    on<ChatSendImageMessage>(_onSendImageMessage);
    on<ChatSendLocationMessage>(_onSendLocationMessage);
    on<ChatMarkAsRead>(_onMarkAsRead);
    on<ChatDeleteMessage>(_onDeleteMessage);
    on<ChatDelete>(_onDelete);
  }

  /// Creates a new chat
  Future<void> _onCreate(ChatCreate event, Emitter<ChatState> emit) async {
    emit(const ChatLoading());
    try {
      final chatId = await _chatRepository.createChat(
        taskId: event.taskId,
        customerId: event.customerId,
        agentId: event.agentId,
      );

      emit(ChatCreated(chatId));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Loads chat by task ID
  Future<void> _onLoadByTaskId(
      ChatLoadByTaskId event, Emitter<ChatState> emit) async {
    emit(const ChatLoading());
    try {
      await emit.forEach(
        _chatRepository.streamChatByTaskId(event.taskId),
        onData: (chat) {
          if (chat != null) {
            return ChatLoaded(chat);
          } else {
            return const ChatError('Chat not found');
          }
        },
        onError: (error, stackTrace) => ChatError(error.toString()),
      );
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Loads user's chats
  Future<void> _onLoadUserChats(
      ChatLoadUserChats event, Emitter<ChatState> emit) async {
    emit(const ChatLoading());
    try {
      await emit.forEach(
        _chatRepository.streamUserChats(event.userId),
        onData: (chats) => ChatListLoaded(chats),
        onError: (error, stackTrace) => ChatError(error.toString()),
      );
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Loads messages
  Future<void> _onLoadMessages(
      ChatLoadMessages event, Emitter<ChatState> emit) async {
    emit(const ChatLoading());
    try {
      await emit.forEach(
        _chatRepository.streamMessages(event.chatId),
        onData: (messages) => ChatMessagesLoaded(messages),
        onError: (error, stackTrace) => ChatError(error.toString()),
      );
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Sends text message
  Future<void> _onSendTextMessage(
      ChatSendTextMessage event, Emitter<ChatState> emit) async {
    try {
      await _chatRepository.sendMessage(
        chatId: event.chatId,
        senderId: event.senderId,
        text: event.text,
      );

      emit(const ChatMessageSent());
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Sends image message
  Future<void> _onSendImageMessage(
      ChatSendImageMessage event, Emitter<ChatState> emit) async {
    try {
      await _chatRepository.sendImageMessage(
        chatId: event.chatId,
        senderId: event.senderId,
        imageFile: event.imageFile,
        caption: event.caption,
      );

      emit(const ChatMessageSent());
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Sends location message
  Future<void> _onSendLocationMessage(
      ChatSendLocationMessage event, Emitter<ChatState> emit) async {
    try {
      await _chatRepository.sendLocationMessage(
        chatId: event.chatId,
        senderId: event.senderId,
        latitude: event.latitude,
        longitude: event.longitude,
        address: event.address,
      );

      emit(const ChatMessageSent());
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Marks messages as read
  Future<void> _onMarkAsRead(
      ChatMarkAsRead event, Emitter<ChatState> emit) async {
    try {
      await _chatRepository.markMessagesAsRead(
        chatId: event.chatId,
        userId: event.userId,
      );

      emit(const ChatMarkedAsRead());
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Deletes message
  Future<void> _onDeleteMessage(
      ChatDeleteMessage event, Emitter<ChatState> emit) async {
    try {
      await _chatRepository.deleteMessage(event.chatId, event.messageId);
      emit(const ChatMessageDeleted());
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  /// Deletes chat
  Future<void> _onDelete(ChatDelete event, Emitter<ChatState> emit) async {
    emit(const ChatLoading());
    try {
      await _chatRepository.deleteChat(event.chatId);
      emit(const ChatDeleted());
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }
}
