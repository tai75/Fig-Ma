import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'empty_state_widget.dart';
import 'job_detail_screen.dart';
import 'job_model.dart';
import 'services/job_service.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({
    super.key,
    this.showBackButton = true,
  });

  final bool showBackButton;

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  bool _isLoading = true;
  String? _error;
  List<JobData> _savedJobs = <JobData>[];
  List<JobData> _appliedJobs = <JobData>[];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        JobService.fetchSavedJobs(),
        JobService.fetchAppliedJobs(),
      ]);

      if (!mounted) return;

      setState(() {
        _savedJobs = results[0] as List<JobData>;
        _appliedJobs = results[1] as List<JobData>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: AppTheme.veryLightGray,
          appBar: AppBar(
            backgroundColor: AppTheme.veryLightGray,
            elevation: 0,
            scrolledUnderElevation: 0,
            automaticallyImplyLeading: false,
            leading: widget.showBackButton
                ? IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                  )
                : null,
            title: const Text(
              'Saved / Applied',
              style: TextStyle(
                fontFamily: 'sans-serif',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Trạng thái ứng tuyển',
                onPressed: () => Navigator.pushNamed(context, '/application-status'),
                icon: const Icon(Icons.insights_outlined, color: Colors.black87),
              ),
              IconButton(
                tooltip: 'Dòng thời gian',
                onPressed: () => Navigator.pushNamed(context, '/application-timeline'),
                icon: const Icon(Icons.timeline_outlined, color: Colors.black87),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  Navigator.pushNamed(context, value);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem<String>(
                    value: '/interview-scheduling',
                    child: Text('Đặt lịch phỏng vấn'),
                  ),
                  PopupMenuItem<String>(
                    value: '/job-requirements',
                    child: Text('Checklist yêu cầu'),
                  ),
                  PopupMenuItem<String>(
                    value: '/withdraw-application',
                    child: Text('Rút đơn ứng tuyển'),
                  ),
                ],
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(74),
              child: Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: const TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Color(0xFF64748B),
                  labelStyle: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: 'Saved Jobs'),
                    Tab(text: 'Applied Jobs'),
                  ],
                ),
              ),
            ),
          ),
          body: SafeArea(
            top: false,
            child: RefreshIndicator(
              onRefresh: _loadData,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            _ErrorCard(message: _error!, onRetry: _loadData),
                          ],
                        )
                      : TabBarView(
                          children: [
                            _JobList(jobs: _savedJobs, emptyTitle: 'Bạn chưa lưu công việc nào'),
                            _JobList(jobs: _appliedJobs, emptyTitle: 'Bạn chưa ứng tuyển công việc nào'),
                          ],
                        ),
            ),
          ),
        ),
      ),
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({required this.jobs, required this.emptyTitle});

  final List<JobData> jobs;
  final String emptyTitle;

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return EmptyStateWidget(
        imagePath: '',
        title: emptyTitle,
        subtitle: 'Hãy thao tác lưu hoặc ứng tuyển từ màn hình Trang chủ.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      itemCount: jobs.length,
      separatorBuilder: (_, index2) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final job = jobs[index];
        return _JobStatusCard(job: job);
      },
    );
  }
}

class _JobStatusCard extends StatelessWidget {
  const _JobStatusCard({required this.job});

  final JobData job;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => JobDetailScreen(job: job),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEAF2FF),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      job.companyLogo,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: const TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          job.company,
                          style: const TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                job.location,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 12,
                  color: Color(0xFF7E8793),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                job.salary,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (job.isSaved) const _StatusChip(label: 'Saved', bg: Color(0xFFEAF2FF), fg: AppTheme.primaryBlue),
                  if (job.isSaved && job.isApplied) const SizedBox(width: 8),
                  if (job.isApplied) const _StatusChip(label: 'Applied', bg: Color(0xFFDCFCE7), fg: Color(0xFF15803D)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'sans-serif',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          const Text(
            'Không thể tải dữ liệu',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}
