import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'services/chat_service.dart';

class ArchivedMessagesScreen extends StatefulWidget {
  const ArchivedMessagesScreen({Key? key}) : super(key: key);

  @override
  State<ArchivedMessagesScreen> createState() => _ArchivedMessagesScreenState();
}

class _ArchivedMessagesScreenState extends State<ArchivedMessagesScreen> {
  late Future<List<ChatConversation>> _futureArchived;
  bool _didMutate = false;

  @override
  void initState() {
    super.initState();
    _futureArchived = ChatService.fetchArchivedConversations();
  }

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: WillPopScope(
        onWillPop: () async {
          Navigator.of(context).pop(_didMutate);
          return false;
        },
        child: Scaffold(
          backgroundColor: AppTheme.veryLightGray,
          appBar: AppBar(
            title: const Text('Tin nhắn đã lưu trữ'),
            centerTitle: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            actions: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _futureArchived = ChatService.fetchArchivedConversations();
                  });
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: FutureBuilder<List<ChatConversation>>(
            future: _futureArchived,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          snapshot.error.toString().replaceFirst('Exception: ', ''),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _futureArchived = ChatService.fetchArchivedConversations();
                            });
                          },
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final conversations = snapshot.data ?? [];
              if (conversations.isEmpty) {
                return const Center(
                  child: Text('Chưa có tin nhắn nào được lưu trữ'),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: conversations.length,
                itemBuilder: (context, index) => _buildMessageCard(conversations[index]),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMessageCard(ChatConversation conversation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.blue[100],
              borderRadius: BorderRadius.circular(25),
            ),
            alignment: Alignment.center,
            child: Text(
              conversation.avatarLabel,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryBlue),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(conversation.companyName, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  conversation.lastMessage.isEmpty ? 'Không có nội dung' : conversation.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.unarchive),
            onPressed: () async {
              await ChatService.archiveConversation(conversationId: conversation.id, archived: false);
              if (!mounted) return;
              setState(() {
                _didMutate = true;
                _futureArchived = ChatService.fetchArchivedConversations();
              });
            },
          ),
        ],
      ),
    );
  }
}
