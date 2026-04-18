import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'custom_widgets.dart';
import 'job_category_selection_screen.dart';
import 'skills_screen.dart';
import 'services/profile_setup_summary_service.dart';
import 'work_detail_forms_screen.dart';

class WorkProfileSetupScreen extends StatefulWidget {
  const WorkProfileSetupScreen({
    super.key,
    this.openedFromSettings = false,
  });

  final bool openedFromSettings;

  @override
  State<WorkProfileSetupScreen> createState() => _WorkProfileSetupScreenState();
}

class _WorkProfileSetupScreenState extends State<WorkProfileSetupScreen> {
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _selectedIndustry;
  String? _selectedEmploymentType = 'Toan thoi gian';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _currentRole = false;

  @override
  void dispose() {
    _companyController.dispose();
    _locationController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _openIndustrySelection() async {
    final value = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) => JobCategorySelectionScreen(initialValue: _selectedIndustry),
      ),
    );

    if (value != null) {
      setState(() => _selectedIndustry = value);
    }
  }

  Future<void> _openEmploymentTypeSheet() async {
    const items = [
      'Toan thoi gian',
      'Ban thoi gian',
      'Lam viec tu do',
      'Ky thuc tap',
      'Viec kinh doanh',
      'Tu chu',
    ];

    var tempSelected = _selectedEmploymentType;

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.veryLightGray,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close, size: 30),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Vui long chon',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...items.map(
                      (item) => InkWell(
                        onTap: () => setModalState(() => tempSelected = item),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    fontFamily: 'sans-serif',
                                    fontSize: 19,
                                    fontWeight: FontWeight.w600,
                                    color: tempSelected == item
                                        ? const Color(0xFFD0D0D0)
                                        : Colors.black,
                                  ),
                                ),
                              ),
                              if (tempSelected == item)
                                const Icon(Icons.check, color: Color(0xFFBEBEBE), size: 28),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      text: 'Luu',
                      onPressed: () => Navigator.of(sheetContext).pop(tempSelected),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (selected != null) {
      setState(() => _selectedEmploymentType = selected);
    }
  }

  Future<void> _pickDate({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (start) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return '';
    }
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _onSaveContinue() async {
    await ProfileSetupSummaryService.saveWorkProfile(<String, dynamic>{
      'company': _companyController.text.trim(),
      'location': _locationController.text.trim(),
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'industry': _selectedIndustry ?? '',
      'employmentType': _selectedEmploymentType ?? '',
      'startDate': _formatDate(_startDate),
      'endDate': _currentRole ? 'Hiện tại' : _formatDate(_endDate),
      'currentRole': _currentRole,
    });
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProjectDetailInputScreen(
          openedFromSettings: widget.openedFromSettings,
        ),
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
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: Colors.black),
          ),
          titleSpacing: 0,
          title: const Text(
            'Thiet lap ho so cua ban',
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
          child: Center(
            child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: const LinearProgressIndicator(
                            value: 0.32,
                            minHeight: 6,
                            color: AppTheme.primaryBlue,
                            backgroundColor: Color(0xFFDADDE2),
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Hien tai ban dang lam viec o\ndau?',
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(12, 14, 12, 18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFCBD7E5),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Chi tiet cong ty',
                                style: TextStyle(
                                  fontFamily: 'sans-serif',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _PickerField(
                                label: _selectedIndustry ?? 'Loai nganh cong viec',
                                onTap: _openIndustrySelection,
                              ),
                              const SizedBox(height: 12),
                              _RoundedInput(
                                controller: _companyController,
                                hint: 'Ten cong ty',
                                icon: Icons.business_outlined,
                              ),
                              const SizedBox(height: 12),
                              _RoundedInput(
                                controller: _locationController,
                                hint: 'Vi tri',
                                icon: Icons.location_on_outlined,
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Chi tiet cong viec',
                                style: TextStyle(
                                  fontFamily: 'sans-serif',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _PickerField(
                                label: _selectedEmploymentType ?? 'Loai hinh viec lam',
                                onTap: _openEmploymentTypeSheet,
                              ),
                              const SizedBox(height: 12),
                              _RoundedInput(
                                controller: _titleController,
                                hint: 'Tieu de cong viec (Vi du: DEV)',
                                icon: Icons.work_outline,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Checkbox(
                                    value: _currentRole,
                                    onChanged: (value) {
                                      setState(() => _currentRole = value ?? false);
                                    },
                                    side: const BorderSide(color: Color(0xFFBFC4CB), width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  const Expanded(
                                    child: Text(
                                      'Hien tai toi dang dam nhiem vai tro nay.',
                                      style: TextStyle(
                                        fontFamily: 'sans-serif',
                                        color: Color(0xFFA0A5AD),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _PickerWithIconField(
                                hint: _startDate == null ? 'Tu' : _formatDate(_startDate),
                                onTap: () => _pickDate(start: true),
                              ),
                              const SizedBox(height: 12),
                              _PickerWithIconField(
                                hint: _endDate == null ? 'Den' : _formatDate(_endDate),
                                onTap: _currentRole ? null : () => _pickDate(start: false),
                                disabled: _currentRole,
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
                                    hintText: 'Mo ta cong viec',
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
                        const SizedBox(height: 18),
                        TextButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Ban co the them mot muc kinh nghiem moi sau khi luu.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add, color: Colors.black, size: 30),
                          label: const Text(
                            'Them kinh nghiem trong qua khu',
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: PrimaryButton(
                    text: 'Luu & Tiep tuc',
                    onPressed: _onSaveContinue,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => const SkillsScreen()),
                    );
                  },
                  child: const Text(
                    'Bo qua ngay bay gio',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFC0C0C0),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 16,
                    color: Color(0xFF9AA0A8),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, size: 30, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundedInput extends StatelessWidget {
  const _RoundedInput({
    required this.controller,
    required this.hint,
    required this.icon,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;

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

class _PickerWithIconField extends StatelessWidget {
  const _PickerWithIconField({
    required this.hint,
    this.onTap,
    this.disabled = false,
  });

  final String hint;
  final VoidCallback? onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: disabled ? const Color(0xFFB8BDC6) : Colors.black,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  hint,
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    color: disabled ? const Color(0xFFB8BDC6) : const Color(0xFF9CA3AF),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
