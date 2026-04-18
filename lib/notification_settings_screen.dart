import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _jobAlerts = true;
  bool _messageAlerts = true;
  bool _systemAlerts = true;
  bool _emailSummary = false;

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: Scaffold(
        backgroundColor: AppTheme.veryLightGray,
        appBar: AppBar(
          backgroundColor: AppTheme.veryLightGray,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text(
            'Cài đặt thông báo',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
            _NotificationSwitchTile(
              icon: Icons.work_outline,
              title: 'Thông báo việc làm mới',
              subtitle: 'Nhận thông báo khi có việc làm phù hợp.',
              value: _jobAlerts,
              onChanged: (value) => setState(() => _jobAlerts = value),
            ),
            const SizedBox(height: 12),
            _NotificationSwitchTile(
              icon: Icons.chat_bubble_outline,
              title: 'Thông báo tin nhắn',
              subtitle: 'Nhận thông báo khi có tin nhắn từ nhà tuyển dụng.',
              value: _messageAlerts,
              onChanged: (value) => setState(() => _messageAlerts = value),
            ),
            const SizedBox(height: 12),
            _NotificationSwitchTile(
              icon: Icons.notifications_none,
              title: 'Thông báo hệ thống',
              subtitle: 'Nhắc nhở hoàn thiện hồ sơ và cập nhật ứng dụng.',
              value: _systemAlerts,
              onChanged: (value) => setState(() => _systemAlerts = value),
            ),
            const SizedBox(height: 12),
            _NotificationSwitchTile(
              icon: Icons.email_outlined,
              title: 'Tổng hợp qua email',
              subtitle: 'Nhận bản tóm tắt thông báo hàng ngày qua email.',
              value: _emailSummary,
              onChanged: (value) => setState(() => _emailSummary = value),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationSwitchTile extends StatelessWidget {
  const _NotificationSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD8DDE3)),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.white,
        activeTrackColor: AppTheme.primaryBlue,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        secondary: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.primaryBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'sans-serif',
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'sans-serif',
            color: Color(0xFF7E8793),
          ),
        ),
      ),
    );
  }
}