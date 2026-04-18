import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  static const List<_NotificationGroup> _groups = [
    _NotificationGroup(
      title: 'Hôm nay',
      items: [
        _NotificationItem(
          title: 'Có việc làm mới phù hợp với bạn',
          subtitle: 'Flutter Studio vừa đăng tin tuyển dụng.',
          icon: Icons.work_outline,
          iconColor: Color(0xFF2563EB),
        ),
        _NotificationItem(
          title: 'Bạn có tin nhắn mới',
          subtitle: 'Creative Lab đã gửi một tin nhắn.',
          icon: Icons.chat_bubble_outline,
          iconColor: Color(0xFF8B5CF6),
        ),
      ],
    ),
    _NotificationGroup(
      title: 'Hôm qua',
      items: [
        _NotificationItem(
          title: 'Hồ sơ của bạn đã được cập nhật',
          subtitle: 'Các thay đổi mới đã được lưu thành công.',
          icon: Icons.person_outline,
          iconColor: Color(0xFF16A34A),
        ),
        _NotificationItem(
          title: 'Nhắc nhở hoàn thiện hồ sơ',
          subtitle: 'Hãy bổ sung kỹ năng để tăng cơ hội ứng tuyển.',
          icon: Icons.notifications_none,
          iconColor: Color(0xFFF59E0B),
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: Scaffold(
        backgroundColor: AppTheme.veryLightGray,
        appBar: AppBar(
          backgroundColor: AppTheme.veryLightGray,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text('Thông báo'),
        ),
        body: SafeArea(
          top: false,
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _groups.length,
            itemBuilder: (context, index) {
              final group = _groups[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.title,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...group.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _NotificationTile(item: item),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final _NotificationItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: item.iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: item.iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationGroup {
  const _NotificationGroup({
    required this.title,
    required this.items,
  });

  final String title;
  final List<_NotificationItem> items;
}

class _NotificationItem {
  const _NotificationItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
}
