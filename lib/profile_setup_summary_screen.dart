import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'services/auth_service.dart';
import 'services/profile_setup_summary_service.dart';

class ProfileSetupSummaryScreen extends StatefulWidget {
  const ProfileSetupSummaryScreen({super.key});

  @override
  State<ProfileSetupSummaryScreen> createState() => _ProfileSetupSummaryScreenState();
}

class _ProfileSetupSummaryScreenState extends State<ProfileSetupSummaryScreen> {
  late Future<Map<String, dynamic>> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = _loadSummary();
  }

  Future<Map<String, dynamic>> _loadSummary() async {
    final user = await AuthService.getSavedUser() ?? <String, dynamic>{};
    final summary = await ProfileSetupSummaryService.getSummary();
    return <String, dynamic>{
      'user': user,
      'summary': summary,
    };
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
          title: const Text(
            'Tổng quan hồ sơ',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _summaryFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final payload = snapshot.data ?? <String, dynamic>{};
            final user = (payload['user'] as Map<String, dynamic>? ?? <String, dynamic>{});
            final summary = (payload['summary'] as Map<String, dynamic>? ?? <String, dynamic>{});

            final personal = summary['personal'] as Map<String, dynamic>? ?? <String, dynamic>{};
            final education = summary['education'] as List<Map<String, dynamic>>? ?? <Map<String, dynamic>>[];
            final work = summary['work'] as Map<String, dynamic>? ?? <String, dynamic>{};
            final project = summary['project'] as Map<String, dynamic>? ?? <String, dynamic>{};
            final skills = summary['skills'] as List<String>? ?? <String>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              children: [
                _SectionCard(
                  title: 'Thông tin tài khoản',
                  children: [
                    _line('Họ tên', _pick(user, ['name', 'full_name'])),
                    _line('Email', _pick(user, ['email'])),
                    _line('Số điện thoại', _pick(user, ['phone'])),
                    _line('Địa chỉ', _pick(user, ['address'])),
                    _line('Bio', _pick(user, ['bio'])),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Dữ liệu đã chọn trong setup',
                  children: [
                    _line('Quốc gia', (summary['country'] ?? '').toString()),
                    _line('Kinh nghiệm', (summary['experience'] ?? '').toString()),
                    _line('Tuổi', _pick(personal, ['age'])),
                    _line('Giới tính', _pick(personal, ['gender'])),
                    _line('Mã PIN', _pick(personal, ['pin'])),
                    _line('Địa điểm', _pick(personal, ['location'])),
                    _line('Số nhà/đường', _pick(personal, ['street'])),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Học vấn',
                  children: education.isEmpty
                      ? [_line('Thông tin', '')]
                      : education.map((item) {
                          final school = _pick(item, ['school']);
                          final degree = _pick(item, ['degree']);
                          final field = _pick(item, ['field']);
                          final year = _pick(item, ['graduationYear']);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              '- $school | $degree | $field | $year',
                              style: const TextStyle(
                                fontFamily: 'sans-serif',
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Công việc và dự án',
                  children: [
                    _line('Công ty hiện tại', _pick(work, ['company'])),
                    _line('Vị trí', _pick(work, ['title'])),
                    _line('Nơi làm việc', _pick(work, ['location'])),
                    _line('Loại công việc', _pick(work, ['employmentType'])),
                    _line('Ngành nghề', _pick(work, ['industry'])),
                    _line('Tên dự án', _pick(project, ['name'])),
                    _line('Vai trò dự án', _pick(project, ['role'])),
                    _line('Mô tả', _pick(project, ['description'])),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Kỹ năng',
                  children: [
                    if (skills.isEmpty)
                      _line('Danh sách', '')
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: skills
                            .map(
                              (skill) => Chip(
                                label: Text(skill),
                                backgroundColor: const Color(0xFFDDEEFF),
                                side: BorderSide.none,
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    final display = value.trim().isEmpty ? 'Chưa cập nhật' : value.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontFamily: 'sans-serif', color: Colors.black87),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: display),
          ],
        ),
      ),
    );
  }

  String _pick(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      final value = source[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return '';
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}
