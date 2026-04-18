import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'job_detail_screen.dart';
import 'job_model.dart' as models;
import 'services/application_service.dart';

class ApplicationTimelineScreen extends StatefulWidget {
  const ApplicationTimelineScreen({super.key});

  @override
  State<ApplicationTimelineScreen> createState() => _ApplicationTimelineScreenState();
}

class _ApplicationTimelineScreenState extends State<ApplicationTimelineScreen> {
  late Future<List<ApplicationData>> _futureApplications;
  ApplicationData? _selectedApplication;
  Future<ApplicationTimelineData>? _timelineFuture;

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
        title: const Text('Dòng thời gian ứng tuyển'),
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
                _selectApplication(applications.first);
              }
            });
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Chọn một đơn để xem dòng thời gian',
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
                    onTap: () => _selectApplication(application),
                  ),
                );
              }),
              const SizedBox(height: 8),
              FutureBuilder<ApplicationTimelineData>(
                future: _timelineFuture,
                builder: (context, timelineSnapshot) {
                  if (timelineSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(18),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (timelineSnapshot.hasError) {
                    return _ErrorState(
                      message: timelineSnapshot.error.toString().replaceFirst('Exception: ', ''),
                      onRetry: () => _selectApplication(selected),
                    );
                  }

                  final timelineData = timelineSnapshot.data;
                  if (timelineData == null || timelineData.timeline.isEmpty) {
                    return _TimelineEmptyState(application: selected);
                  }

                  return _TimelineDetailCard(
                    application: selected,
                    timelineData: timelineData,
                    onOpenJob: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(builder: (_) => JobDetailScreen(job: selected.toJobData())),
                      );
                    },
                  );
                },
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
      _selectedApplication = null;
      _timelineFuture = null;
    });
  }

  void _selectApplication(ApplicationData application) {
    setState(() {
      _selectedApplication = application;
      _timelineFuture = ApplicationService.fetchApplicationTimeline(application.jobId);
    });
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
                child: Text(application.companyLogo, style: const TextStyle(fontSize: 22)),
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

class _TimelineDetailCard extends StatelessWidget {
  const _TimelineDetailCard({
    required this.application,
    required this.timelineData,
    required this.onOpenJob,
  });

  final ApplicationData application;
  final ApplicationTimelineData timelineData;
  final VoidCallback onOpenJob;

  @override
  Widget build(BuildContext context) {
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
            'Dòng thời gian chi tiết',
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
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...timelineData.timeline.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == timelineData.timeline.length - 1;
            return Column(
              children: [
                _TimelineItem(event: item),
                if (!isLast)
                  Container(
                    margin: const EdgeInsets.only(left: 18),
                    width: 2,
                    height: 24,
                    color: const Color(0xFFD1D5DB),
                  ),
              ],
            );
          }),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onOpenJob,
                  child: const Text('Xem tin tuyển dụng'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.event});

  final ApplicationTimelineEvent event;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(event.status);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            event.completed ? Icons.check : Icons.radio_button_unchecked,
            size: 18,
            color: color,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                event.description,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _shortDate(event.timestamp),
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
              'Bạn chưa có dòng thời gian nào',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'sans-serif', fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy ứng tuyển một công việc trước để hệ thống ghi lại dòng thời gian.',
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

class _TimelineEmptyState extends StatelessWidget {
  const _TimelineEmptyState({required this.application});

  final ApplicationData application;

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
          Text(
            'Hiện tại: ${_statusLabel(application.status)}',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _statusDescription(application.status, application.company),
            style: const TextStyle(fontFamily: 'sans-serif', color: Color(0xFF334155)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Chưa có lịch sử thay đổi trạng thái nào khác.',
            style: TextStyle(fontFamily: 'sans-serif', color: Color(0xFF64748B)),
          ),
        ],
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
