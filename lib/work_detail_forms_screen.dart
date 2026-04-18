import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'custom_widgets.dart';
import 'services/auth_service.dart';
import 'services/profile_setup_summary_service.dart';
import 'home_screen.dart';

class WorkExperienceDetailScreen extends StatelessWidget {
  const WorkExperienceDetailScreen({
    super.key,
    this.openedFromSettings = false,
  });

  final bool openedFromSettings;

  @override
  Widget build(BuildContext context) {
    return _BaseDetailScreen(
      isProject: false,
      openedFromSettings: openedFromSettings,
      title: 'Chi tiết công việc',
      hint: 'Nhập thông tin kinh nghiệm làm việc trước đây',
    );
  }
}

class ProjectDetailInputScreen extends StatelessWidget {
  const ProjectDetailInputScreen({
    super.key,
    this.openedFromSettings = false,
  });

  final bool openedFromSettings;

  @override
  Widget build(BuildContext context) {
    return _BaseDetailScreen(
      isProject: true,
      openedFromSettings: openedFromSettings,
      title: 'Chi tiết dự án',
      hint: 'Nhập thông tin các dự án bạn đã tham gia',
    );
  }
}

class _BaseDetailScreen extends StatefulWidget {
  const _BaseDetailScreen({
    required this.title,
    required this.hint,
    required this.isProject,
    required this.openedFromSettings,
  });

  final String title;
  final String hint;
  final bool isProject;
  final bool openedFromSettings;

  @override
  State<_BaseDetailScreen> createState() => _BaseDetailScreenState();
}

class _BaseDetailScreenState extends State<_BaseDetailScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _locationController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _onSaveAndContinue() async {
    if (!widget.isProject) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ProjectDetailInputScreen(
            openedFromSettings: widget.openedFromSettings,
          ),
        ),
      );
      return;
    }

    await ProfileSetupSummaryService.saveProjectDetail(<String, dynamic>{
      'name': _nameController.text.trim(),
      'role': _roleController.text.trim(),
      'location': _locationController.text.trim(),
      'from': _fromController.text.trim(),
      'to': _toController.text.trim(),
      'description': _descriptionController.text.trim(),
    });

    await AuthService.markProfileSetupCompleted();
    if (!mounted) return;

    if (widget.openedFromSettings) {
      Navigator.of(context).popUntil(
        (route) => route.isFirst || route.settings.name == '/SettingsScreen',
      );
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const HomeScreen(),
      ),
      (route) => false,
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
          title: Text(
            widget.title,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: const LinearProgressIndicator(
                      value: 0.38,
                      minHeight: 6,
                      color: AppTheme.primaryBlue,
                      backgroundColor: Color(0xFFDADDE2),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD7E5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.hint,
                              style: const TextStyle(
                                fontFamily: 'sans-serif',
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _RoundedInput(
                              hint: widget.isProject ? 'Tên dự án' : 'Tên công ty',
                              icon: Icons.business_outlined,
                              controller: _nameController,
                            ),
                            const SizedBox(height: 12),
                            _RoundedInput(
                              hint: widget.isProject
                                  ? 'Vai trò trong dự án'
                                  : 'Tiêu đề công việc (Ví dụ: DEV)',
                              icon: Icons.work_outline,
                              controller: _roleController,
                            ),
                            const SizedBox(height: 12),
                            _RoundedInput(
                              hint: 'Vị trí',
                              icon: Icons.location_on_outlined,
                              controller: _locationController,
                            ),
                            const SizedBox(height: 12),
                            _RoundedInput(
                              hint: 'Từ',
                              icon: Icons.calendar_month_outlined,
                              controller: _fromController,
                            ),
                            const SizedBox(height: 12),
                            _RoundedInput(
                              hint: 'Đến',
                              icon: Icons.calendar_month_outlined,
                              controller: _toController,
                            ),
                            const SizedBox(height: 12),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(26),
                              ),
                              child: TextField(
                                controller: _descriptionController,
                                maxLines: 5,
                                decoration: const InputDecoration(
                                  hintText: 'Mô tả công việc',
                                  hintStyle: TextStyle(
                                    fontFamily: 'sans-serif',
                                    color: Color(0xFF8B9098),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide.none,
                                    borderRadius: BorderRadius.all(Radius.circular(26)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    text: 'Lưu & Tiếp tục',
                    onPressed: _onSaveAndContinue,
                  ),
                ],
              ),
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _RoundedInput extends StatelessWidget {
  const _RoundedInput({
    required this.hint,
    required this.icon,
    this.controller,
  });

  final String hint;
  final IconData icon;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'sans-serif',
          color: Color(0xFF9CA3AF),
          fontWeight: FontWeight.w700,
        ),
        prefixIcon: Icon(icon, color: Colors.black),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.3),
        ),
      ),
    );
  }
}
