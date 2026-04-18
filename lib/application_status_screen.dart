import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'job_detail_screen.dart';
import 'job_model.dart' as models;
import 'services/application_service.dart';

class ApplicationStatusScreen extends StatefulWidget {
  const ApplicationStatusScreen({super.key});

  @override
  State<ApplicationStatusScreen> createState() => _ApplicationStatusScreenState();
}

class _ApplicationStatusScreenState extends State<ApplicationStatusScreen> {
  late Future<List<ApplicationData>> _futureApplications;
  ApplicationData? _selectedApplication;

  @override
  void initState() {
    super.initState();
    _futureApplications = ApplicationService.fetchApplications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.veryLightGray,
      appBar: AppBar(
        title: const Text('Trạng thái ứng tuyển'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _reloadApplications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<ApplicationData>>(
        future: _futureApplications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErrorState(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
              onRetry: _reloadApplications,
            );
          }

          final applications = snapshot.data ?? <ApplicationData>[];
          if (applications.isEmpty) {
            return _EmptyState(onRefresh: _reloadApplications);
          }

          final selected = _selectedApplication ?? applications.first;
          if (_selectedApplication == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _selectedApplication = applications.first;
                });
              }
            });
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SummaryCard(applications: applications),
              const SizedBox(height: 16),
              const Text(
                'Các đơn đã ứng tuyển',
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              ...applications.map((application) {
                final isSelected = application.jobId == selected.jobId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ApplicationCard(
                    application: application,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedApplication = application;
                      });
                    },
                  ),
                );
              }),
              const SizedBox(height: 12),
              _StatusDetailCard(
                application: selected,
                onOpenJob: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => JobDetailScreen(job: selected.toJobData())),
                  );
                },
                onShowInsight: () => _showApplicationInsight(selected),
              ),
            ],
          );
        },
      ),
    );
  }

  void _reloadApplications() {
    setState(() {
      _futureApplications = ApplicationService.fetchApplications();
    });
  }

  Future<void> _showApplicationInsight(ApplicationData application) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    try {
      final insight = await ApplicationService.fetchApplicationInsight(application.jobId);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      final suggestedStatus = (insight.insight['suggestedStatus'] ?? 'pending').toString();
      final confidence = insight.insight['confidence'];
      final reasoning = (insight.insight['reasoning'] ?? 'Chưa có giải thích').toString();
      final signals = insight.insight['signals'];

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Gợi ý AI cho đơn ứng tuyển'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Trạng thái đề xuất: $suggestedStatus'),
                  const SizedBox(height: 8),
                  Text('Độ tin cậy: ${confidence ?? 'N/A'}'),
                  const SizedBox(height: 8),
                  Text('Giải thích: $reasoning'),
                  if (signals is List && signals.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text('Tín hiệu đã đọc:'),
                    const SizedBox(height: 6),
                    ...signals.whereType<Map<String, dynamic>>().map((signal) {
                      final label = (signal['label'] ?? signal['type'] ?? 'signal').toString();
                      final detail = (signal['detail'] ?? signal['value'] ?? '').toString();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $label${detail.isEmpty ? '' : ': $detail'}'),
                      );
                    }),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Đóng'),
              ),
            ],
          );
        },
      );
    } catch (err) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Không thể tải gợi ý AI'),
            content: Text(err.toString().replaceFirst('Exception: ', '')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Đóng'),
              ),
            ],
          );
        },
      );
    }
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.applications});

  final List<ApplicationData> applications;

  @override
  Widget build(BuildContext context) {
    final pendingCount = applications.where((item) => item.status == 'pending' || item.status == 'submitted').length;
    final activeCount = applications.where((item) => item.status == 'reviewing' || item.status == 'interview' || item.status == 'offered').length;
    final doneCount = applications.where((item) => item.status == 'accepted' || item.status == 'rejected' || item.status == 'withdrawn').length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          _MiniStat(label: 'Tổng', value: applications.length.toString()),
          _MiniStat(label: 'Đang xử lý', value: activeCount.toString()),
          _MiniStat(label: 'Hoàn tất', value: doneCount.toString()),
          _MiniStat(label: 'Mới gửi', value: pendingCount.toString()),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.application,
    required this.isSelected,
    required this.onTap,
  });

  final ApplicationData application;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(application.status);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isSelected ? AppTheme.primaryBlue : const Color(0xFFE5E7EB), width: isSelected ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF2FF),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  application.companyLogo,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.title,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      application.company,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Nộp lúc ${_shortDate(application.appliedAt)}',
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _statusLabel(application.status),
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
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

class _StatusDetailCard extends StatelessWidget {
  const _StatusDetailCard({
    required this.application,
    required this.onOpenJob,
    required this.onShowInsight,
  });

  final ApplicationData application;
  final VoidCallback onOpenJob;
  final VoidCallback onShowInsight;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(application.status);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chi tiết trạng thái',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF2FF),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(application.companyLogo, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.title,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      application.company,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      application.location,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _statusLabel(application.status),
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _statusDescription(application.status, application.company),
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 13,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Cập nhật gần nhất: ${_shortDate(application.updatedAt.isEmpty ? application.appliedAt : application.updatedAt)}',
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onOpenJob,
                  child: const Text('Xem tin tuyển dụng'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onShowInsight,
                  child: const Text('Xem AI'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Thử lại')),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Bạn chưa có đơn ứng tuyển nào',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'sans-serif', fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy ứng tuyển một công việc trước, rồi quay lại đây để xem trạng thái.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'sans-serif', color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRefresh, child: const Text('Tải lại')),
          ],
        ),
      ),
    );
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'reviewing':
      return Colors.orange;
    case 'interview':
      return Colors.blue;
    case 'offered':
      return Colors.purple;
    case 'accepted':
      return Colors.green;
    case 'rejected':
      return Colors.red;
    case 'withdrawn':
      return Colors.grey;
    default:
      return const Color(0xFF0F766E);
  }
}

String _statusLabel(String status) {
  switch (status) {
    case 'pending':
    case 'submitted':
      return 'Đã gửi';
    case 'reviewing':
      return 'Đang xem xét';
    case 'interview':
      return 'Phỏng vấn';
    case 'offered':
      return 'Đề nghị nhận việc';
    case 'accepted':
      return 'Trúng tuyển';
    case 'rejected':
      return 'Bị từ chối';
    case 'withdrawn':
      return 'Đã rút đơn';
    default:
      return 'Không rõ';
  }
}

String _statusDescription(String status, String company) {
  switch (status) {
    case 'pending':
    case 'submitted':
      return 'Đơn của bạn đã được gửi tới $company.';
    case 'reviewing':
      return '$company đang xem xét hồ sơ của bạn.';
    case 'interview':
      return 'Bạn đã được mời phỏng vấn tại $company.';
    case 'offered':
      return '$company đã gửi lời đề nghị làm việc.';
    case 'accepted':
      return 'Bạn đã chính thức trúng tuyển tại $company.';
    case 'rejected':
      return 'Hồ sơ của bạn chưa phù hợp với $company.';
    case 'withdrawn':
      return 'Bạn đã rút đơn khỏi $company.';
    default:
      return 'Trạng thái ứng tuyển của bạn tại $company.';
  }
}

String _shortDate(String value) {
  if (value.isEmpty) {
    return 'Chưa rõ';
  }
  final normalized = value.replaceFirst('T', ' ');
  return normalized.length > 16 ? normalized.substring(0, 16) : normalized;
}

extension on ApplicationData {
  models.JobData toJobData() {
    return models.JobData(
      id: jobId,
      companyId: 0,
      companyLogo: companyLogo,
      title: title,
      company: company,
      location: location,
      salary: salary,
      category: category,
      isApplied: true,
    );
  }
}
