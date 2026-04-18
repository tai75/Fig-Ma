import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'chat_detail_screen.dart';
import 'company_profile_screen.dart';
import 'custom_widgets.dart';
import 'job_model.dart';
import 'services/chat_service.dart';
import 'services/job_service.dart';

class JobDetailScreen extends StatefulWidget {
  const JobDetailScreen({
    super.key,
    required this.job,
  });

  final JobData job;

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  late JobData _job;
  bool _isSaving = false;
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    _job = widget.job;
    _refreshJobState();
  }

  Future<void> _refreshJobState() async {
    try {
      final latest = await JobService.fetchJobById(_job.id);
      if (!mounted || latest == null) return;
      setState(() {
        _job = latest;
      });
    } catch (_) {
      // Keep current UI state if refresh fails.
    }
  }

  Future<void> _toggleSave() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);
    try {
      await JobService.toggleSavedJob(jobId: _job.id, saved: !_job.isSaved);
      if (!mounted) return;
      setState(() {
        _job = _job.copyWith(isSaved: !_job.isSaved);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_job.isSaved ? 'Đã lưu công việc' : 'Đã bỏ lưu công việc'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _applyJob() async {
    if (_isApplying || _job.isApplied) return;

    setState(() => _isApplying = true);
    try {
      await JobService.applyJob(jobId: _job.id);
      if (!mounted) return;
      setState(() {
        _job = _job.copyWith(isApplied: true);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ứng tuyển thành công'),
          backgroundColor: Colors.green,
        ),
      );

      await _openCompanyChat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isApplying = false);
      }
    }
  }

  Future<void> _openCompanyChat() async {
    try {
      final conversations = await ChatService.fetchConversations();

      final normalizedCompany = _job.company.trim().toLowerCase();
      final companyConversation = conversations.cast<ChatConversation?>().firstWhere(
            (conversation) {
              if (conversation == null) return false;
              final conversationName = conversation.companyName.trim().toLowerCase();
              return conversationName == normalizedCompany ||
                  conversationName.contains(normalizedCompany) ||
                  normalizedCompany.contains(conversationName);
            },
            orElse: () => null,
          );

      if (companyConversation == null) {
        throw Exception('Chưa có cuộc trò chuyện với công ty này');
      }

      if (!mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ChatDetailScreen(
            conversationId: companyConversation.id,
            companyName: companyConversation.companyName,
            avatarLabel: companyConversation.avatarLabel,
            isOnline: companyConversation.isOnline,
            isMuted: companyConversation.isMuted,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _openCompanyProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CompanyProfileScreen(
          companyId: _job.companyId,
          companyName: _job.company,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _isSaving ? null : _toggleSave,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(
                                _job.isSaved ? Icons.bookmark : Icons.bookmark_border,
                                color: _job.isSaved ? AppTheme.primaryBlue : Colors.black54,
                              ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x12000000),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                          border: Border.all(color: const Color(0xFFE3E7EC)),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _job.companyLogo,
                          style: const TextStyle(fontSize: 42),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _job.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _job.company,
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 15,
                          color: Color(0xFF7E8793),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const TabBar(
                              labelColor: Colors.white,
                              unselectedLabelColor: Color(0xFF94A3B8),
                              indicatorSize: TabBarIndicatorSize.tab,
                              indicator: BoxDecoration(
                                color: AppTheme.primaryBlue,
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                              ),
                              dividerColor: Colors.transparent,
                              tabs: [
                                Tab(text: 'Mô tả'),
                                Tab(text: 'Công ty'),
                                Tab(text: 'Đánh giá'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _DescriptionTab(
                                bullets: const [
                                  'Thiết kế giao diện mobile theo hệ thống sản phẩm hiện tại.',
                                  'Phối hợp với Product Manager và Developer trong quá trình phát triển.',
                                  'Tối ưu trải nghiệm người dùng dựa trên dữ liệu và phản hồi.',
                                  'Xây dựng design system và component library.',
                                ],
                              ),
                              ListView(
                                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                                children: [
                                  _InfoRow(label: 'Tên công ty', value: _job.company),
                                  _InfoRow(label: 'Địa điểm', value: _job.location),
                                  _InfoRow(label: 'Mức lương', value: _job.salary),
                                  _InfoRow(label: 'Danh mục', value: _job.category),
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    onPressed: _openCompanyProfile,
                                    icon: const Icon(Icons.business),
                                    label: const Text('Xem hồ sơ công ty'),
                                  ),
                                ],
                              ),
                              ListView(
                                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                                children: const [
                                  _ReviewCard(
                                    title: '4.8/5',
                                    subtitle: 'Mức độ hài lòng của ứng viên rất cao',
                                  ),
                                  SizedBox(height: 12),
                                  _ReviewCard(
                                    title: 'Môi trường tốt',
                                    subtitle: 'Đồng đội thân thiện, quy trình rõ ràng.',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving ? null : _toggleSave,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(_job.isSaved ? Icons.bookmark : Icons.bookmark_border),
                      label: Text(_job.isSaved ? 'Đã lưu' : 'Lưu'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: _isApplying
                        ? const Center(child: CircularProgressIndicator())
                        : PrimaryButton(
                            text: _job.isApplied ? 'Nhắn tin với công ty' : 'Nộp đơn ngay',
                            onPressed: _job.isApplied ? _openCompanyChat : _applyJob,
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

class _DescriptionTab extends StatelessWidget {
  const _DescriptionTab({required this.bullets});

  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      itemCount: bullets.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 9),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppTheme.primaryBlue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  bullets[index],
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'sans-serif',
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              color: Color(0xFF7E8793),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              color: Color(0xFF7E8793),
            ),
          ),
        ],
      ),
    );
  }
}
