import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'login_screen.dart';

class AccountDeleteSuccessScreen extends StatefulWidget {
  const AccountDeleteSuccessScreen({super.key});

  @override
  State<AccountDeleteSuccessScreen> createState() =>
      _AccountDeleteSuccessScreenState();
}

class _AccountDeleteSuccessScreenState extends State<AccountDeleteSuccessScreen> {
  @override
  void initState() {
    super.initState();
    _redirectToLogin();
  }

  Future<void> _redirectToLogin() async {
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.veryLightGray,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDCFCE7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFF16A34A),
                    size: 58,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Đã xóa thành công',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tài khoản của bạn đã được xóa khỏi hệ thống.\nĐang chuyển về màn hình đăng nhập...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 15,
                    height: 1.5,
                    color: AppTheme.textSecondary,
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