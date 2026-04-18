import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'services/chat_service.dart';

class ChatDetailScreen extends StatefulWidget {
  const ChatDetailScreen({
    super.key,
    required this.conversationId,
    required this.companyName,
    required this.avatarLabel,
    required this.isOnline,
    this.isMuted = false,
  });

  final String conversationId;
  final String companyName;
  final String avatarLabel;
  final bool isOnline;
  final bool isMuted;

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  late TextEditingController _messageController;
  late FocusNode _messageFocusNode;
  final List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  late bool _isMuted;
  bool _didMutateConversation = false;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _messageFocusNode = FocusNode();
    _isMuted = widget.isMuted;
    _loadMessages();
  }
  @override
  void dispose() {
    _messageController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);
    try {
      final messages = await ChatService.fetchMessages(widget.conversationId);
      if (mounted) {
        setState(() {
          _messages.clear();
          _messages.addAll(messages);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSending = true);
    try {
      await ChatService.sendMessage(
        conversationId: widget.conversationId,
        text: text,
      );
      if (mounted) {
        setState(() {
          _messageController.clear();
          _didMutateConversation = true;
        });
        await _loadMessages();
        setState(() => _isSending = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi gửi tin nhắn: ${e.toString().replaceFirst('Exception: ', '')}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showCompanyProfile() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.companyName),
        content: const Text('Nhà tuyển dụng đang hoạt động và sẵn sàng trao đổi thêm trong cuộc trò chuyện này.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSearchInChat() async {
    final controller = TextEditingController();
    final results = List<ChatMessage>.from(_messages);

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSearchState) {
            return AlertDialog(
              title: const Text('Tìm kiếm trong chat'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: controller,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Nhập từ khóa...',
                      ),
                      onChanged: (value) {
                        final keyword = value.trim().toLowerCase();
                        setSearchState(() {
                          results
                            ..clear()
                            ..addAll(
                              _messages.where(
                                (message) => message.text.toLowerCase().contains(keyword),
                              ),
                            );
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: results.isEmpty
                          ? const Center(child: Text('Không có kết quả'))
                          : ListView.builder(
                              itemCount: results.length,
                              itemBuilder: (context, index) {
                                final item = results[index];
                                return ListTile(
                                  dense: true,
                                  title: Text(
                                    item.text,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(item.senderName),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Đóng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _toggleMute() async {
    final nextMuted = !_isMuted;
    await ChatService.toggleConversationMute(
      conversationId: widget.conversationId,
      muted: nextMuted,
    );
    if (!mounted) return;
    setState(() {
      _isMuted = nextMuted;
      _didMutateConversation = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(nextMuted ? 'Đã tắt thông báo hội thoại' : 'Đã bật lại thông báo hội thoại'),
      ),
    );
  }

  Future<void> _deleteConversation() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa hội thoại'),
        content: const Text('Bạn có chắc chắn muốn xóa hội thoại này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    await ChatService.deleteConversation(conversationId: widget.conversationId);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _archiveConversation() async {
    await ChatService.archiveConversation(
      conversationId: widget.conversationId,
      archived: true,
    );
    if (!mounted) return;
    setState(() {
      _didMutateConversation = true;
    });
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu trữ hội thoại')),
    );
  }

  Future<void> _showOptionsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.72,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: ListView(
                shrinkWrap: true,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tùy chọn',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _OptionTile(
                    icon: Icons.person_outline,
                    label: 'Xem hồ sơ',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _showCompanyProfile();
                    },
                  ),
                  _OptionTile(
                    icon: Icons.search,
                    label: 'Tìm kiếm trong chat',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _showSearchInChat();
                    },
                  ),
                  _OptionTile(
                    icon: _isMuted ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                    label: _isMuted ? 'Bật thông báo' : 'Tắt thông báo',
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await _toggleMute();
                    },
                  ),
                  _OptionTile(
                    icon: Icons.archive_outlined,
                    label: 'Lưu trữ hội thoại',
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await _archiveConversation();
                    },
                  ),
                  _OptionTile(
                    icon: Icons.delete_outline,
                    label: 'Xóa hội thoại',
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await _deleteConversation();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1F5F9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(_didMutateConversation),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              alignment: Alignment.center,
              child: Text(
                widget.avatarLabel,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryBlue,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.companyName,
                    style: const TextStyle(
                      fontFamily: 'sans-serif',
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.isOnline ? 'Đang hoạt động' : 'Ngoại tuyến',
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          color: Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _showOptionsSheet(context),
              icon: const Icon(Icons.more_vert, color: Colors.black),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _messages.isEmpty
              ? const Center(
                  child: Text(
                    'Không có tin nhắn nào',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      color: Color(0xFF64748B),
                      fontSize: 15,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  itemCount: _messages.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    return _MessageRow(message: message);
                  },
                ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.attach_file, color: Color(0xFF64748B)),
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    focusNode: _messageFocusNode,
                    enabled: !_isSending,
                    textInputAction: TextInputAction.send,
                    style: const TextStyle(
                      fontFamily: 'sans-serif',
                      color: Colors.black,
                      fontSize: 15,
                    ),
                    cursorColor: AppTheme.primaryBlue,
                    onSubmitted: (_) => _isSending ? null : _sendMessage(),
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: 'Nhập tin nhắn...',
                      hintStyle: TextStyle(
                        fontFamily: 'sans-serif',
                        color: Color(0xFF94A3B8),
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _isSending ? Colors.grey[300] : AppTheme.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: _isSending ? null : _sendMessage,
                      icon: _isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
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

class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final Alignment alignment = message.isMe ? Alignment.centerRight : Alignment.centerLeft;
    final CrossAxisAlignment crossAxisAlignment =
        message.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final Color bubbleColor = message.isMe ? AppTheme.primaryBlue : const Color(0xFFE5E7EB);
    final Color textColor = message.isMe ? Colors.white : Colors.black;

    final timeLabel = _formatTime(message.timestamp);

    return Align(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 290),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                fontFamily: 'sans-serif',
                color: textColor,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            timeLabel,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              color: Color(0xFF94A3B8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m trước';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h trước';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.black87),
      title: Text(
        label,
        style: const TextStyle(
          fontFamily: 'sans-serif',
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
    );
  }
}
