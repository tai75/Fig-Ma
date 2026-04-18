import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'country_selection_screen.dart';
import 'custom_widgets.dart';

class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({
    super.key,
    this.openedFromSettings = false,
  });

  final bool openedFromSettings;

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: Scaffold(
        backgroundColor: AppTheme.veryLightGray,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              const Text(
                'THIẾT LẬP HỒ SƠ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontWeight: FontWeight.w700,
                  fontSize: 36,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Vui lòng hoàn thành hồ sơ của bạn để\nchúng tôi có thể mang đến cho bạn\ntrải nghiệm tốt nhất',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                  color: Color(0xFF9AA0A6),
                  height: 1.35,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.contact_page,
                size: 260,
                color: AppTheme.primaryBlue,
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Tiếp tục',
                onPressed: () {
                  Navigator.push(
                    context,
                    CupertinoPageRoute<void>(
                      builder: (_) => CountrySelectionScreen(
                        openedFromSettings: openedFromSettings,
                      ),
                    ),
                  );
                },
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}