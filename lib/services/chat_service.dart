import 'package:http/http.dart' as http;
import 'dart:convert';

import '../config.dart';
import 'auth_service.dart';

class ChatService {
  static const String _baseUrl = '${AppConfig.apiBaseUrl}/messages';

  static Future<List<ChatConversation>> fetchConversations() async {
    return fetchConversationsWithArchive(archived: false);
  }

  static Future<List<ChatConversation>> fetchArchivedConversations() async {
    return fetchConversationsWithArchive(archived: true);
  }

  static Future<List<ChatConversation>> fetchConversationsWithArchive({required bool archived}) async {
    if (AppConfig.useMockData) {
      return archived ? _mockArchivedConversations : _mockConversations;
    }

    final token = await AuthService.getSavedToken();
    if (token == null) throw Exception('No auth token found');

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/conversations?archived=${archived ? 1 : 0}'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> data = decoded is Map<String, dynamic>
            ? (decoded['data'] as List<dynamic>? ?? <dynamic>[])
            : (decoded as List<dynamic>);
        return data
            .map((json) => ChatConversation.fromJson(json as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized');
      } else {
        throw Exception('Failed to load conversations');
      }
    } catch (e) {
      throw Exception('Failed to fetch conversations: $e');
    }
  }

  static Future<List<ChatMessage>> fetchMessages(String conversationId) async {
    if (AppConfig.useMockData) {
      return _mockMessages;
    }

    final token = await AuthService.getSavedToken();
    if (token == null) throw Exception('No auth token found');

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/conversations/$conversationId'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> data = decoded is Map<String, dynamic>
            ? (decoded['data'] as List<dynamic>? ?? <dynamic>[])
            : (decoded as List<dynamic>);
        return data
            .map((json) => ChatMessage.fromJson(json as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized');
      } else {
        throw Exception('Failed to load messages');
      }
    } catch (e) {
      throw Exception('Failed to fetch messages: $e');
    }
  }

  static Future<ChatMessage> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    if (AppConfig.useMockData) {
      return ChatMessage(
        id: DateTime.now().millisecond.toString(),
        conversationId: conversationId,
        senderId: 1,
        senderName: 'You',
        text: text,
        timestamp: DateTime.now(),
        isMe: true,
      );
    }

    final token = await AuthService.getSavedToken();
    if (token == null) throw Exception('No auth token found');

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/conversations/$conversationId/send'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'text': text}),
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        final messageJson = decoded is Map<String, dynamic>
            ? (decoded['data'] as Map<String, dynamic>? ?? decoded)
            : <String, dynamic>{};
        return ChatMessage.fromJson(messageJson);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized');
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  static ChatMessage? parseAutoReplyFromSendResponse(String responseBody) {
    final decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, dynamic>) return null;

    final aiReply = decoded['aiReply'];
    if (aiReply is! Map<String, dynamic>) return null;

    return ChatMessage.fromJson(aiReply);
  }

  static Future<void> toggleConversationMute({
    required String conversationId,
    required bool muted,
  }) async {
    if (AppConfig.useMockData) return;

    final token = await AuthService.getSavedToken();
    if (token == null) throw Exception('No auth token found');

    final response = await http.patch(
      Uri.parse('$_baseUrl/conversations/$conversationId/mute'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'muted': muted}),
    ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

    if (response.statusCode != 200) {
      throw Exception('Không thể cập nhật trạng thái thông báo');
    }
  }

  static Future<void> deleteConversation({required String conversationId}) async {
    if (AppConfig.useMockData) return;

    final token = await AuthService.getSavedToken();
    if (token == null) throw Exception('No auth token found');

    final response = await http.delete(
      Uri.parse('$_baseUrl/conversations/$conversationId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

    if (response.statusCode != 200) {
      throw Exception('Không thể xóa hội thoại');
    }
  }

  static Future<void> archiveConversation({
    required String conversationId,
    required bool archived,
  }) async {
    if (AppConfig.useMockData) return;

    final token = await AuthService.getSavedToken();
    if (token == null) throw Exception('No auth token found');

    final response = await http.patch(
      Uri.parse('$_baseUrl/conversations/$conversationId/archive'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'archived': archived}),
    ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

    if (response.statusCode != 200) {
      throw Exception(archived ? 'Không thể lưu trữ hội thoại' : 'Không thể khôi phục hội thoại');
    }
  }

  static List<ChatMessage> get _mockMessages => [
    ChatMessage(
      id: '1',
      conversationId: 'conv_dummy',
      senderId: 10,
      senderName: 'Flutter Studio',
      text: 'Chào bạn, chúng tôi đã xem hồ sơ của bạn.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      isMe: false,
    ),
    ChatMessage(
      id: '2',
      conversationId: 'conv_dummy',
      senderId: 1,
      senderName: 'You',
      text: 'Cảm ơn anh/chị, tôi rất mong nhận được phản hồi.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 58)),
      isMe: true,
    ),
    ChatMessage(
      id: '3',
      conversationId: 'conv_dummy',
      senderId: 10,
      senderName: 'Flutter Studio',
      text: 'Bạn có thể cho biết thêm về kinh nghiệm gần đây không?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 57)),
      isMe: false,
    ),
  ];

  static List<ChatConversation> get _mockConversations => [
    ChatConversation(
      id: 'conv_1',
      companyName: 'Flutter Studio',
      avatarLabel: 'FS',
      isOnline: true,
      isMuted: false,
      unreadCount: 2,
      lastMessage: 'Chúng tôi đã nhận được hồ sơ của bạn.',
      lastMessageTime: '09:41',
    ),
    ChatConversation(
      id: 'conv_2',
      companyName: 'Creative Lab',
      avatarLabel: 'CL',
      isOnline: false,
      isMuted: false,
      unreadCount: 0,
      lastMessage: 'Bạn có thể gửi thêm portfolio không?',
      lastMessageTime: '08:20',
    ),
    ChatConversation(
      id: 'conv_3',
      companyName: 'Tech Vision',
      avatarLabel: 'TV',
      isOnline: true,
      isMuted: false,
      unreadCount: 1,
      lastMessage: 'Buổi phỏng vấn sẽ diễn ra vào thứ Sáu.',
      lastMessageTime: 'Hôm qua',
    ),
  ];

  static List<ChatConversation> get _mockArchivedConversations => [
    ChatConversation(
      id: 'conv_arch_1',
      companyName: 'Archived Studio',
      avatarLabel: 'AS',
      isOnline: false,
      isMuted: false,
      isArchived: true,
      unreadCount: 0,
      lastMessage: 'Cuộc trò chuyện này đã được lưu trữ.',
      lastMessageTime: 'Hôm qua',
    ),
  ];
}

class ChatMessage {
  final String id;
  final String conversationId;
  final int senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool isMe;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String? ?? '',
      conversationId: json['conversation_id'] as String? ?? '',
      senderId: json['sender_id'] as int? ?? 0,
      senderName: json['sender_name'] as String? ?? 'Unknown',
      text: json['text'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      isMe: json['is_me'] as bool? ?? false,
    );
  }
}

class ChatConversation {
  final String id;
  final String companyName;
  final String avatarLabel;
  final bool isOnline;
  final bool isMuted;
  final bool isArchived;
  final int unreadCount;
  final String lastMessage;
  final String lastMessageTime;

  ChatConversation({
    required this.id,
    required this.companyName,
    required this.avatarLabel,
    required this.isOnline,
    required this.isMuted,
    this.isArchived = false,
    required this.unreadCount,
    required this.lastMessage,
    required this.lastMessageTime,
  });

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    return ChatConversation(
      id: json['id'] as String? ?? '',
      companyName: json['company_name'] as String? ?? 'Unknown',
      avatarLabel: json['avatar_label'] as String? ?? '?',
      isOnline: json['is_online'] == true || json['is_online'] == 1,
      isMuted: json['is_muted'] == true || json['is_muted'] == 1,
      isArchived: json['is_archived'] == true || json['is_archived'] == 1,
      unreadCount: json['unread_count'] as int? ?? 0,
      lastMessage: json['last_message'] as String? ?? '',
      lastMessageTime: json['last_message_time'] as String? ?? '',
    );
  }
}
