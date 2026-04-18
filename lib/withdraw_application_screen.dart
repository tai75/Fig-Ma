import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'services/application_service.dart';

class WithdrawApplicationScreen extends StatefulWidget {
  const WithdrawApplicationScreen({Key? key}) : super(key: key);

  @override
  State<WithdrawApplicationScreen> createState() => _WithdrawApplicationScreenState();
}

class _WithdrawApplicationScreenState extends State<WithdrawApplicationScreen> {
  late Future<List<ApplicationData>> _futureApplications;
  ApplicationData? _selectedApplication;
  bool _isSubmitting = false;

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
        title: const Text('Rút lại đơn ứng tuyển'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _reload,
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
              onRetry: _reload,
            );
          }

          final allApplications = snapshot.data ?? <ApplicationData>[];
          final applications = allApplications
              .where((item) => item.status != 'withdrawn' && item.status != 'accepted' && item.status != 'rejected')
              .toList();

          if (applications.isEmpty) {
            return _EmptyState(onRefresh: _reload);
          }

          final selectedJobId = _selectedApplication?.jobId;
          final selected = applications.firstWhere(
            (item) => item.jobId == selectedJobId,
            orElse: () => applications.first,
          );

          if (_selectedApplication == null || _selectedApplication!.jobId != selected.jobId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _selectedApplication = selected;
                });
              }
            });
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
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
                      'Chọn đơn muốn rút',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ApplicationData>(
                      value: selected,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Đơn ứng tuyển',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      items: applications
                          .map(
                            (application) => DropdownMenuItem<ApplicationData>(
                              value: application,
                              child: Text('${application.title} • ${application.company}'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedApplication = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _ApplicationBrief(application: selected),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4F2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Hành động này sẽ chuyển trạng thái đơn sang "Đã rút" và lưu vào lịch sử trạng thái.',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 12,
                          color: Color(0xFF9A3412),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Hủy'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : () => _withdrawSelected(selected),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Text('Rút lại', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _reload() {
    setState(() {
      _futureApplications = ApplicationService.fetchApplications();
      _selectedApplication = null;
    });
  }

  Future<void> _withdrawSelected(ApplicationData application) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      await ApplicationService.withdrawApplication(application.jobId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã rút đơn ${application.title} tại ${application.company}')),
      );
      _reload();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}

class _ApplicationBrief extends StatelessWidget {
  const _ApplicationBrief({required this.application});

  final ApplicationData application;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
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
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Thử lại'),
            ),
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
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.assignment_turned_in_outlined, size: 44, color: Color(0xFF94A3B8)),
            const SizedBox(height: 12),
            const Text(
              'Không có đơn nào có thể rút',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'sans-serif',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Bạn chỉ có thể rút các đơn đang pending/reviewing/interview/offered.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'sans-serif',
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRefresh, child: const Text('Làm mới')),
          ],
        ),
      ),
    );
  }
}
