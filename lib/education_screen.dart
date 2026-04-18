import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'custom_widgets.dart';
import 'experience_question_screen.dart';
import 'main_wrapper.dart';
import 'services/profile_setup_summary_service.dart';

class EducationScreen extends StatefulWidget {
  const EducationScreen({
    super.key,
    this.openedFromSettings = false,
  });

  final bool openedFromSettings;

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  final List<EducationInfo> _educationList = [EducationInfo()];

  Future<void> _saveEducationAndContinue() async {
    final data = _educationList
        .map(
          (education) => <String, dynamic>{
            'school': education.schoolNameController.text.trim(),
            'degree': education.degreeController.text.trim(),
            'field': education.fieldController.text.trim(),
            'graduationYear': education.graduationYearController.text.trim(),
          },
        )
        .where(
          (item) =>
              (item['school']?.toString() ?? '').isNotEmpty ||
              (item['degree']?.toString() ?? '').isNotEmpty ||
              (item['field']?.toString() ?? '').isNotEmpty ||
              (item['graduationYear']?.toString() ?? '').isNotEmpty,
        )
        .toList();

    await ProfileSetupSummaryService.saveEducationList(data);
    if (!mounted) return;

    Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (_) => ExperienceQuestionScreen(
          openedFromSettings: widget.openedFromSettings,
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final EducationInfo info in _educationList) {
      info.dispose();
    }
    super.dispose();
  }

  void _addEducationBlock() {
    setState(() {
      _educationList.add(EducationInfo());
    });
  }

  void _removeEducationBlock(int index) {
    if (_educationList.length <= 1) {
      return;
    }
    setState(() {
      final EducationInfo removed = _educationList.removeAt(index);
      removed.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color cardColor = AppTheme.softBlueBackground;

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
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: const LinearProgressIndicator(
                    value: 0.4,
                    minHeight: 6,
                    color: AppTheme.primaryBlue,
                    backgroundColor: Color(0xFFDADDE2),
                  ),
                ),
                const SizedBox(height: 26),
                const Text(
                  'Giáo dục',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const Divider(
                  height: 20,
                  color: Color(0xFF9CA3AF),
                ),
                const SizedBox(height: 8),
                ...List<Widget>.generate(_educationList.length, (index) {
                  final EducationInfo education = _educationList[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Nhập chi tiết',
                                  style: TextStyle(
                                    fontFamily: 'sans-serif',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              if (_educationList.length > 1)
                                InkWell(
                                  onTap: () => _removeEducationBlock(index),
                                  borderRadius: BorderRadius.circular(20),
                                  child: const Padding(
                                    padding: EdgeInsets.all(2),
                                    child: Icon(
                                      Icons.highlight_off,
                                      color: Colors.red,
                                      size: 28,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            label: '',
                            hintText: 'Tên trường',
                            icon: Icons.school_outlined,
                            controller: education.schoolNameController,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            label: '',
                            hintText: 'Bằng cấp',
                            icon: Icons.workspace_premium_outlined,
                            controller: education.degreeController,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            label: '',
                            hintText: 'Lĩnh vực nghiên cứu',
                            icon: Icons.menu_book_outlined,
                            controller: education.fieldController,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            label: '',
                            hintText: 'Năm tốt nghiệp',
                            icon: Icons.calendar_month_outlined,
                            keyboardType: TextInputType.number,
                            controller: education.graduationYearController,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                Center(
                  child: TextButton.icon(
                    onPressed: _addEducationBlock,
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: Colors.black,
                      size: 26,
                    ),
                    label: const Text(
                      'Thêm chi tiết',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  text: 'Lưu & Tiếp tục',
                  onPressed: _saveEducationAndContinue,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        CupertinoPageRoute<void>(builder: (_) => const MainWrapper()),
                        (route) => false,
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFB5B5B5),
                    ),
                    child: const Text(
                      'Bỏ qua',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class EducationInfo {
  EducationInfo()
      : schoolNameController = TextEditingController(),
        degreeController = TextEditingController(),
        fieldController = TextEditingController(),
        graduationYearController = TextEditingController();

  final TextEditingController schoolNameController;
  final TextEditingController degreeController;
  final TextEditingController fieldController;
  final TextEditingController graduationYearController;

  void dispose() {
    schoolNameController.dispose();
    degreeController.dispose();
    fieldController.dispose();
    graduationYearController.dispose();
  }
}