import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'chat_detail_screen.dart';
import 'empty_state_widget.dart';
import 'message_search_screen.dart';
import 'archived_messages_screen.dart';
import 'pinned_messages_screen.dart';
import 'services/chat_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  late Future<List<ChatConversation>> _conversationsFuture;

  @override
  void initState() {
    super.initState();
    _refreshConversations();
  }

  void _refreshConversations() {
    _conversationsFuture = ChatService.fetchConversations();
  }

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: Scaffold(
        backgroundColor: AppTheme.veryLightGray,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              children: [
                Row(
                children: [
                  const Spacer(),
                  const Text(
                    'Tin nhắn',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const MessageSearchScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.search, color: Colors.black87),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'archived') {
                        final shouldRefresh = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute<bool>(
                            builder: (_) => const ArchivedMessagesScreen(),
                          ),
                        );
                        if (!mounted) return;
                        if (shouldRefresh == true) {
                          setState(_refreshConversations);
                        }
                      } else if (value == 'pinned') {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const PinnedMessagesScreen(conversationName: 'Đã ghim'),
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem<String>(
                        value: 'archived',
                        child: Text('Tin nhắn đã lưu trữ'),
                      ),
                      PopupMenuItem<String>(
                        value: 'pinned',
                        child: Text('Tin nhắn đã ghim'),
                      ),
                    ],
                  ),
                ],
              ),
                const SizedBox(height: 12),
                TextField(
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm tin nhắn',
                  hintStyle: const TextStyle(
                    fontFamily: 'sans-serif',
                    color: Color(0xFFB2B2B2),
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: const Icon(Icons.search, color: Colors.black87),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryBlue,
                      width: 1.3,
                    ),
                  ),
                ),
              ),
                const SizedBox(height: 18),
                Expanded(
                  child: FutureBuilder<List<ChatConversation>>(
                    future: _conversationsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Lỗi: ${snapshot.error}'),
                        );
                      }

                      final conversations = snapshot.data ?? [];

                      return conversations.isEmpty
                          ? const EmptyStateWidget(
                              imagePath: '',
                              title: 'Chưa có tin nhắn',
                              subtitle:
                                  'Khi có nhà tuyển dụng liên hệ, cuộc trò chuyện sẽ xuất hiện tại đây.',
                            )
                          : ListView.builder(
                              itemCount: conversations.length,
                              itemBuilder: (context, index) {
                                final conversation = conversations[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _ConversationTile(
                                    conversation: conversation,
                                    onTap: () async {
                                      final shouldRefresh = await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute<bool>(
                                          builder: (_) => ChatDetailScreen(
                                            conversationId: conversation.id,
                                            companyName: conversation.companyName,
                                            avatarLabel: conversation.avatarLabel,
                                            isOnline: conversation.isOnline,
                                            isMuted: conversation.isMuted,
                                          ),
                                        ),
                                      );
                                      if (!mounted) return;
                                      if (shouldRefresh == true) {
                                        setState(_refreshConversations);
                                      }
                                    },
                                  ),
                                );
                              },
                            );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation, required this.onTap});

  final ChatConversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: const Color(0xFFEAF2FF),
                    child: Text(
                      conversation.avatarLabel,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  if (conversation.isOnline)
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 1.5)),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.companyName,
                            style: const TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        if (conversation.isMuted)
                          const Icon(
                            Icons.notifications_off_outlined,
                            size: 16,
                            color: Color(0xFF94A3B8),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      conversation.lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    conversation.lastMessageTime,
                    style: const TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (conversation.unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        conversation.unreadCount.toString(),
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
