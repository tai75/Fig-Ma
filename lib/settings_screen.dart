import 'package:flutter/material.dart';

import 'account_delete_success_screen.dart';
import 'app_theme.dart';
import 'auth_guard.dart';
import 'edit_bio_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'notification_settings_screen.dart';
import 'portfolio_management_screen.dart';
import 'profile_setup_screen.dart';
import 'profile_setup_summary_screen.dart';
import 'services/auth_service.dart';
import 'security_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.showBackButton = true,
  });

  final bool showBackButton;

  Future<void> _openProfileEntry(BuildContext context) async {
    final shouldOpenSetup = await AuthService.shouldOpenProfileSetup();
    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => shouldOpenSetup
            ? const ProfileSetupScreen(openedFromSettings: true)
            : const EditProfileScreen(),
      ),
    );
  }

  Future<void> _openProfileReview(BuildContext context) async {
    final shouldOpenSetup = await AuthService.shouldOpenProfileSetup();
    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => shouldOpenSetup
            ? const ProfileSetupScreen(openedFromSettings: true)
            : const ProfileSetupSummaryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: Scaffold(
        backgroundColor: AppTheme.veryLightGray,
        appBar: AppBar(
        backgroundColor: AppTheme.veryLightGray,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: showBackButton
            ? IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: Colors.black),
              )
            : null,
        title: const Text(
          'Cài đặt',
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
            const Text(
              'Hồ sơ & tài khoản',
              style: TextStyle(
                fontFamily: 'sans-serif',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.person_outline,
              title: 'Hồ sơ cá nhân',
              subtitle: 'Thiết lập hoặc chỉnh sửa thông tin hồ sơ',
              onTap: () => _openProfileEntry(context),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.badge_outlined,
              title: 'Về tôi',
              subtitle: 'Chỉnh sửa phần giới thiệu bản thân',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const EditBioScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.folder_open_outlined,
              title: 'Hồ sơ năng lực',
              subtitle: 'Quản lý file CV và tài liệu đính kèm',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const PortfolioManagementScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.notifications_none,
              title: 'Thông báo',
              subtitle: 'Quản lý thông báo ứng dụng',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationSettingsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.lock_outline,
              title: 'Bảo mật',
              subtitle: 'Đổi mật khẩu và quyền riêng tư',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const SecuritySettingsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.language,
              title: 'Ngôn ngữ',
              subtitle: 'Tiếng Việt',
              onTap: () {},
            ),
            const SizedBox(height: 18),
            const Text(
              'Tính năng nâng cao',
              style: TextStyle(
                fontFamily: 'sans-serif',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.account_circle_outlined,
              title: 'Cài đặt tài khoản',
              subtitle: 'Email, số điện thoại và quyền riêng tư',
              onTap: () => Navigator.pushNamed(context, '/account-settings'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Quyền riêng tư & dữ liệu',
              subtitle: 'Kiểm soát dữ liệu cá nhân của bạn',
              onTap: () => Navigator.pushNamed(context, '/privacy-and-data'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.credit_card_outlined,
              title: 'Phương thức thanh toán',
              subtitle: 'Quản lý thẻ và thanh toán',
              onTap: () => Navigator.pushNamed(context, '/payment-methods'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.workspace_premium_outlined,
              title: 'Nâng cấp Premium',
              subtitle: 'Mở khóa tính năng nâng cao',
              onTap: () => Navigator.pushNamed(context, '/premium'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.help_outline,
              title: 'Trung tâm trợ giúp',
              subtitle: 'FAQ và liên hệ hỗ trợ',
              onTap: () => Navigator.pushNamed(context, '/help-center'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.feedback_outlined,
              title: 'Gửi phản hồi',
              subtitle: 'Đóng góp ý kiến cải thiện ứng dụng',
              onTap: () => Navigator.pushNamed(context, '/feedback'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.lock_person_outlined,
              title: 'Xác thực 2 lớp',
              subtitle: 'Tăng cường bảo mật đăng nhập',
              onTap: () => Navigator.pushNamed(context, '/two-factor-auth'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.history_edu_outlined,
              title: 'Lịch sử thông báo',
              subtitle: 'Xem lại các thông báo trước đó',
              onTap: () => Navigator.pushNamed(context, '/notification-history'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.description_outlined,
              title: 'Mẫu CV',
              subtitle: 'Duyệt và chọn mẫu CV có sẵn',
              onTap: () => Navigator.pushNamed(context, '/cv-templates'),
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.public_outlined,
              title: 'Hồ sơ công khai',
              subtitle: 'Xem hồ sơ của bạn dưới góc nhìn nhà tuyển dụng',
              onTap: () => Navigator.pushNamed(context, '/public-profile'),
            ),
            const SizedBox(height: 18),
            const Text(
              'Phiên làm việc',
              style: TextStyle(
                fontFamily: 'sans-serif',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 10),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.delete_outline,
              title: 'Xóa tài khoản',
              subtitle: 'Xóa vĩnh viễn dữ liệu tài khoản của bạn',
              danger: true,
              onTap: () async {
                final shouldDelete = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      title: const Text(
                        'Xóa tài khoản?',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      content: const Text(
                        'Hành động này không thể hoàn tác. Toàn bộ dữ liệu hồ sơ và lịch sử ứng tuyển sẽ bị xóa.',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          color: Color(0xFF64748B),
                          height: 1.45,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(false),
                          child: const Text('Hủy'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(dialogContext).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(96, 40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Xóa'),
                        ),
                      ],
                    );
                  },
                );

                if (shouldDelete == true && context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AccountDeleteSuccessScreen(),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.logout,
              title: 'Đăng xuất',
              subtitle: 'Thoát khỏi tài khoản hiện tại',
              danger: true,
              onTap: () async {
                final shouldLogout = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      title: const Text(
                        'Đăng xuất?',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      content: const Text(
                        'Bạn có chắc chắn muốn đăng xuất?',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          color: Color(0xFF64748B),
                          height: 1.45,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(false),
                          child: const Text('Hủy'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(dialogContext).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(96, 40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Đăng xuất'),
                        ),
                      ],
                    );
                  },
                );

                if (shouldLogout != true || !context.mounted) {
                  return;
                }

                await AuthService.logoutCurrentUser();
                if (!context.mounted) return;

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) => const LoginScreen(),
                  ),
                  (route) => false,
                );
              },
            ),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.slideshow_outlined,
              title: 'Xem lại giới thiệu',
              subtitle: 'Xem lại các thông tin hồ sơ đã thiết lập',
              onTap: () => _openProfileReview(context),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = danger ? const Color(0xFFDC2626) : AppTheme.primaryBlue;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: accentColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'sans-serif',
            fontWeight: FontWeight.w700,
            color: danger ? const Color(0xFFB91C1C) : Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'sans-serif',
            color: Color(0xFF7E8793),
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF7E8793)),
      ),
    );
  }
}
