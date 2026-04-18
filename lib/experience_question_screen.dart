import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'custom_widgets.dart';
import 'skills_screen.dart';
import 'services/profile_setup_summary_service.dart';
import 'work_profile_setup_screen.dart';

enum ExperienceChoice { yes, no }

class ExperienceQuestionScreen extends StatefulWidget {
  const ExperienceQuestionScreen({
    super.key,
    this.openedFromSettings = false,
  });

  final bool openedFromSettings;

  @override
  State<ExperienceQuestionScreen> createState() => _ExperienceQuestionScreenState();
}

class _ExperienceQuestionScreenState extends State<ExperienceQuestionScreen> {
  ExperienceChoice? _selectedChoice;

  Future<void> _onContinuePressed() async {
    if (_selectedChoice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn một tùy chọn.')),
      );
      return;
    }

    await ProfileSetupSummaryService.saveExperienceChoice(
      _selectedChoice == ExperienceChoice.yes ? 'Có kinh nghiệm' : 'Chưa có kinh nghiệm',
    );
    if (!mounted) return;

    if (_selectedChoice == ExperienceChoice.no) {
      Navigator.push(
        context,
        CupertinoPageRoute<void>(builder: (_) => const SkillsScreen()),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Kinh nghiệm làm việc',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC9C9CC),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          child: const Text(
                            'Quay lại',
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            Navigator.push(
                              context,
                              CupertinoPageRoute<void>(
                                builder: (_) => WorkProfileSetupScreen(
                                  openedFromSettings: widget.openedFromSettings,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          child: const Text(
                            'Thêm vào',
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: Colors.black),
          ),
          titleSpacing: 0,
          title: const Text(
            'Thiết lập hồ sơ của bạn',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: const LinearProgressIndicator(
                  value: 0.6,
                  minHeight: 6,
                  color: AppTheme.primaryBlue,
                  backgroundColor: Color(0xFFDADDE2),
                ),
              ),
              const SizedBox(height: 34),
              const Text(
                'Bạn có kinh nghiệm làm việc không?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: _ExperienceChoiceCard(
                      title: 'Có',
                      subtitle: 'Tôi có kinh nghiệm làm việc',
                      icon: Icons.check_circle,
                      iconColor: Colors.green,
                      selected: _selectedChoice == ExperienceChoice.yes,
                      onTap: () {
                        setState(() {
                          _selectedChoice = ExperienceChoice.yes;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ExperienceChoiceCard(
                      title: 'Không',
                      subtitle: 'Tôi chưa có kinh nghiệm',
                      icon: Icons.cancel,
                      iconColor: Colors.red,
                      selected: _selectedChoice == ExperienceChoice.no,
                      onTap: () {
                        setState(() {
                          _selectedChoice = ExperienceChoice.no;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Lưu & Tiếp tục',
                onPressed: _onContinuePressed,
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _ExperienceChoiceCard extends StatelessWidget {
  const _ExperienceChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 270,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: selected ? AppTheme.primaryBlue : const Color(0xFFBFC4CB),
            width: selected ? 2.4 : 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x16000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 44),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF8F949B),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}