import '../core/api_client.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';

class MessagingApi {
  static Future<List<Conversation>> conversations() async {
    final res = await ApiClient.get('/messages/conversations') as List;
    return res.map((e) => Conversation.fromJson(e)).toList();
  }

  /// Recruteur → candidat (ou l'inverse) : crée ou récupère la conversation. Retourne son id.
  static Future<String> startConversation(String recipientUid, String recipientName) async {
    final res = await ApiClient.post('/messages/conversations', {
      'recipientId': recipientUid,
      'recipientName': recipientName,
    });
    return res['id'] as String;
  }

  static Future<List<ChatMessage>> messages(String conversationId) async {
    final res = await ApiClient.get('/messages/conversations/$conversationId/messages') as List;
    return res.map((e) => ChatMessage.fromJson(e)).toList();
  }

  static Future<ChatMessage> send(String conversationId, String content) async {
    final res = await ApiClient.post('/messages/conversations/$conversationId/messages', {'content': content});
    return ChatMessage.fromJson(res);
  }

  static Future<void> markRead(String conversationId) =>
      ApiClient.patch('/messages/conversations/$conversationId/read');

  static Future<int> unreadCount() async {
    final res = await ApiClient.get('/messages/unread-count');
    return res['count'] as int;
  }
}