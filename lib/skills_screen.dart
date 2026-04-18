import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'custom_widgets.dart';
import 'main_wrapper.dart';
import 'services/auth_service.dart';
import 'services/profile_setup_summary_service.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _allSkills = const [
    'Adobe Photoshop',
    'UX Design',
    'UI Design',
    'Figma',
    'Illustrator',
    'Product Design',
    'Web Design',
    'HTML/CSS',
    'Dart',
    'Flutter',
    'JavaScript',
    'React',
  ];

  final Set<String> _selectedSkills = <String>{'Adobe Photoshop', 'UX Design'};

  String _query = '';

  List<String> get _filteredSuggestions {
    final String normalizedQuery = _query.trim().toLowerCase();
    return _allSkills.where((skill) {
      final bool matchesQuery = normalizedQuery.isEmpty || skill.toLowerCase().contains(normalizedQuery);
      return matchesQuery && !_selectedSkills.contains(skill);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showCompletionDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            'Chúc mừng!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          content: const Text(
            'Bạn đã hoàn thành hồ sơ.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'sans-serif',
              color: Color(0xFF8F949B),
              fontWeight: FontWeight.w500,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await ProfileSetupSummaryService.saveSkills(_selectedSkills.toList());
                  await AuthService.markProfileSetupCompleted();
                  if (!mounted) return;
                  if (!dialogContext.mounted) return;

                  Navigator.of(dialogContext).pop();
                  Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute<void>(builder: (_) => const MainWrapper()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  'Đóng',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _addSkill(String skill) {
    setState(() {
      _selectedSkills.add(skill);
      _query = '';
      _searchController.clear();
    });
  }

  void _removeSkill(String skill) {
    setState(() {
      _selectedSkills.remove(skill);
    });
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
            'Kỹ năng',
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
                    value: 0.8,
                    minHeight: 6,
                    color: AppTheme.primaryBlue,
                    backgroundColor: Color(0xFFDADDE2),
                  ),
                ),
                const SizedBox(height: 26),
                const Text(
                  'Kỹ năng',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _query = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm kỹ năng',
                    hintStyle: const TextStyle(
                      fontFamily: 'sans-serif',
                      color: Color(0xFFB2B2B2),
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: const Icon(Icons.search, color: Colors.black87),
                    filled: true,
                    fillColor: const Color(0xFFF1F2F4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: AppTheme.primaryBlue,
                        width: 1.3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Kỹ năng đã chọn',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _selectedSkills.map((skill) {
                    return Chip(
                      backgroundColor: const Color(0xFFDDEEFF),
                      side: BorderSide.none,
                      label: Text(
                        skill,
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      deleteIcon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppTheme.primaryBlue,
                      ),
                      onDeleted: () => _removeSkill(skill),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Gợi ý',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                ..._filteredSuggestions.map((skill) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _addSkill(skill),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFD8DDE3)),
                          ),
                          child: Text(
                            skill,
                            style: const TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (_filteredSuggestions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Không có kỹ năng phù hợp.',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        color: Color(0xFF8F949B),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: 'Hoàn tất',
                  onPressed: _showCompletionDialog,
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