import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';
import '../services/api_service.dart';

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier() : super(ChatState.initial());
  
  final ApiService _apiService = ApiService();
  
  Future<void> loadConversations() async {
    try {
      state = state.copyWith(loading: true);
      final conversations = await _apiService.getConversations();
      state = state.copyWith(
        conversations: conversations.map((c) => Conversation.fromJson(c)).toList(),
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> loadChatHistory(String userId) async {
    try {
      state = state.copyWith(loadingMessages: true);
      final messages = await _apiService.getChatHistory(userId);
      state = state.copyWith(
        messages: messages.map((m) => Message.fromJson(m)).toList(),
        loadingMessages: false,
      );
    } catch (e) {
      state = state.copyWith(
        loadingMessages: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> sendMessage(String receiverId, String message) async {
    try {
      state = state.copyWith(sending: true);
      final sentMessage = await _apiService.sendMessage(receiverId, message);
      final updatedMessages = [...state.messages, Message.fromJson(sentMessage)];
      state = state.copyWith(
        messages: updatedMessages,
        sending: false,
      );
    } catch (e) {
      state = state.copyWith(
        sending: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> sendAIMessage(String message) async {
    try {
      state = state.copyWith(sending: true);
      final response = await _apiService.sendAIMessage(message);
      
      // Add user message
      final userMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: 'user',
        senderName: 'You',
        receiverId: 'ai',
        receiverName: 'AI Assistant',
        message: message,
        timestamp: DateTime.now().toIso8601String(),
        read: true,
      );
      
      // Add AI response
      final aiMessage = Message(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        senderId: 'ai',
        senderName: 'AI Assistant',
        receiverId: 'user',
        receiverName: 'You',
        message: response['response'] ?? 'Sorry, I couldn\'t process your request.',
        timestamp: DateTime.now().toIso8601String(),
        read: true,
      );
      
      final updatedMessages = [...state.messages, userMessage, aiMessage];
      state = state.copyWith(
        messages: updatedMessages,
        sending: false,
      );
    } catch (e) {
      state = state.copyWith(
        sending: false,
        error: e.toString(),
      );
    }
  }
  
  void clearMessages() {
    state = state.copyWith(messages: []);
  }
}

class ChatState {
  final List<Conversation> conversations;
  final List<Message> messages;
  final bool loading;
  final bool loadingMessages;
  final bool sending;
  final String? error;
  
  ChatState({
    required this.conversations,
    required this.messages,
    required this.loading,
    required this.loadingMessages,
    required this.sending,
    this.error,
  });
  
  ChatState.initial()
      : conversations = [],
        messages = [],
        loading = false,
        loadingMessages = false,
        sending = false,
        error = null;
  
  ChatState copyWith({
    List<Conversation>? conversations,
    List<Message>? messages,
    bool? loading,
    bool? loadingMessages,
    bool? sending,
    String? error,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      loading: loading ?? this.loading,
      loadingMessages: loadingMessages ?? this.loadingMessages,
      sending: sending ?? this.sending,
      error: error ?? this.error,
    );
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier();
});