import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'job_detail_screen.dart';
import 'job_model.dart' as models;
import 'services/application_service.dart';
import 'services/interview_service.dart';

class InterviewSchedulingScreen extends StatefulWidget {
  const InterviewSchedulingScreen({Key? key}) : super(key: key);

  @override
  State<InterviewSchedulingScreen> createState() => _InterviewSchedulingScreenState();
}

class _InterviewSchedulingScreenState extends State<InterviewSchedulingScreen> {
  late Future<_InterviewSchedulingData> _futureData;
  ApplicationData? _selectedApplication;
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _meetingLinkController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _futureData = _loadData();
  }

  @override
  void dispose() {
    _locationController.dispose();
    _meetingLinkController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<_InterviewSchedulingData> _loadData() async {
    final results = await Future.wait<dynamic>([
      ApplicationService.fetchApplications(),
      InterviewService.fetchInterviewSchedules(),
    ]);

    final applications = results[0] as List<ApplicationData>;
    final schedules = results[1] as List<InterviewScheduleData>;

    return _InterviewSchedulingData(
      applications: applications,
      schedules: schedules,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.veryLightGray,
      appBar: AppBar(
        title: const Text('Lịch phỏng vấn'),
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
      body: FutureBuilder<_InterviewSchedulingData>(
        future: _futureData,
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

          final data = snapshot.data ?? const _InterviewSchedulingData(applications: [], schedules: []);
          final applications = data.applications;
          final schedules = data.schedules;

          if (applications.isEmpty) {
            return _EmptyState(onRefresh: _reload);
          }

          final selectedJobId = _selectedApplication?.jobId;
          final selected = applications.firstWhere(
            (item) => item.jobId == selectedJobId,
            orElse: () => applications.first,
          );
          final selectedSchedule = _findScheduleForJob(schedules, selected.jobId);

          if (_selectedApplication == null || _selectedApplication!.jobId != selected.jobId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _selectApplication(selected, selectedSchedule);
              }
            });
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryCard(
                  applications: applications,
                  schedules: schedules,
                ),
                const SizedBox(height: 16),
                _ScheduleFormCard(
                  applications: applications,
                  selectedApplication: selected,
                  selectedSchedule: selectedSchedule,
                  selectedDate: _selectedDate,
                  selectedTime: _selectedTime,
                  locationController: _locationController,
                  meetingLinkController: _meetingLinkController,
                  notesController: _notesController,
                  isSubmitting: _isSubmitting,
                  onApplicationChanged: (application) {
                    final schedule = _findScheduleForJob(schedules, application.jobId);
                    _selectApplication(application, schedule);
                  },
                  onPickDate: _pickDate,
                  onPickTime: _pickTime,
                  onSubmit: () => _saveSchedule(selected),
                ),
                const SizedBox(height: 16),
                Text(
                  'Lịch đã đặt',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                ),
                const SizedBox(height: 12),
                if (schedules.isEmpty)
                  _NoSchedulesState(onRefresh: _reload)
                else
                  ...schedules.map((schedule) {
                    final isSelected = schedule.jobId == selected.jobId;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ScheduleCard(
                        schedule: schedule,
                        isSelected: isSelected,
                        onTap: () {
                          final application = applications.firstWhere((item) => item.jobId == schedule.jobId);
                          _selectApplication(application, schedule);
                        },
                        onOpenJob: () {
                          final application = applications.firstWhere((item) => item.jobId == schedule.jobId);
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(builder: (_) => JobDetailScreen(job: application.toJobData())),
                          );
                        },
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _reload() async {
    setState(() {
      _futureData = _loadData();
      _selectedApplication = null;
    });
  }

  void _selectApplication(ApplicationData application, InterviewScheduleData? schedule) {
    setState(() {
      _selectedApplication = application;
      if (schedule != null) {
        _selectedDate = _parseDate(schedule.scheduledDate);
        _selectedTime = _parseTime(schedule.scheduledTime);
        _locationController.text = schedule.location;
        _meetingLinkController.text = schedule.meetingLink;
        _notesController.text = schedule.notes;
      } else {
        _selectedDate = null;
        _selectedTime = null;
        _locationController.clear();
        _meetingLinkController.clear();
        _notesController.clear();
      }
    });
  }

  InterviewScheduleData? _findScheduleForJob(List<InterviewScheduleData> schedules, int jobId) {
    for (final schedule in schedules) {
      if (schedule.jobId == jobId) {
        return schedule;
      }
    }
    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedDate = selected;
      });
    }
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedTime = selected;
      });
    }
  }

  Future<void> _saveSchedule(ApplicationData selectedApplication) async {
    if (_selectedDate == null || _selectedTime == null) {
      _showSnackBar('Vui lòng chọn ngày và giờ phỏng vấn');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await InterviewService.saveInterviewSchedule(
        jobId: selectedApplication.jobId,
        scheduledDate: _formatDate(_selectedDate!),
        scheduledTime: _formatTime(_selectedTime!),
        timezone: 'Asia/Ho_Chi_Minh',
        location: _locationController.text.trim(),
        meetingLink: _meetingLinkController.text.trim(),
        notes: _notesController.text.trim(),
      );

      if (!mounted) return;

      _showSnackBar('Đã lưu lịch phỏng vấn cho ${selectedApplication.company}');
      setState(() {
        _futureData = _loadData();
      });
    } catch (err) {
      if (!mounted) return;
      _showSnackBar(err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  static DateTime? _parseDate(String value) {
    if (value.isEmpty) return null;
    try {
      return DateTime.parse('${value}T00:00:00');
    } catch (_) {
      return null;
    }
  }

  static TimeOfDay? _parseTime(String value) {
    if (value.isEmpty) return null;
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  static String _formatDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  static String _formatTime(TimeOfDay value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }
}

class _InterviewSchedulingData {
  const _InterviewSchedulingData({
    required this.applications,
    required this.schedules,
  });

  final List<ApplicationData> applications;
  final List<InterviewScheduleData> schedules;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.applications,
    required this.schedules,
  });

  final List<ApplicationData> applications;
  final List<InterviewScheduleData> schedules;

  @override
  Widget build(BuildContext context) {
    final interviewApplications = applications.where((item) => item.status == 'interview').length;
    final scheduledCount = schedules.where((item) => item.status != 'cancelled').length;
    final upcomingCount = schedules.where((item) => item.status == 'scheduled' || item.status == 'rescheduled').length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          _MiniStat(label: 'Đơn phỏng vấn', value: interviewApplications.toString()),
          _MiniStat(label: 'Lịch đã lưu', value: scheduledCount.toString()),
          _MiniStat(label: 'Sắp tới', value: upcomingCount.toString()),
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

class _ScheduleFormCard extends StatelessWidget {
  const _ScheduleFormCard({
    required this.applications,
    required this.selectedApplication,
    required this.selectedSchedule,
    required this.selectedDate,
    required this.selectedTime,
    required this.locationController,
    required this.meetingLinkController,
    required this.notesController,
    required this.isSubmitting,
    required this.onApplicationChanged,
    required this.onPickDate,
    required this.onPickTime,
    required this.onSubmit,
  });

  final List<ApplicationData> applications;
  final ApplicationData selectedApplication;
  final InterviewScheduleData? selectedSchedule;
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final TextEditingController locationController;
  final TextEditingController meetingLinkController;
  final TextEditingController notesController;
  final bool isSubmitting;
  final ValueChanged<ApplicationData> onApplicationChanged;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onSubmit;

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
            'Đặt hoặc cập nhật lịch',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ApplicationData>(
            value: selectedApplication,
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
                onApplicationChanged(value);
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPickDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(selectedDate != null ? _formatDateLabel(selectedDate!) : 'Chọn ngày'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPickTime,
                  icon: const Icon(Icons.schedule_outlined),
                  label: Text(selectedTime != null ? selectedTime!.format(context) : 'Chọn giờ'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: locationController,
            decoration: InputDecoration(
              labelText: 'Địa điểm hoặc nơi phỏng vấn',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: meetingLinkController,
            decoration: InputDecoration(
              labelText: 'Link họp / meeting link',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: notesController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Ghi chú',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 12),
          if (selectedSchedule != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Đã có lịch cho đơn này, lưu mới sẽ cập nhật lại.',
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 12,
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : onSubmit,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(selectedSchedule == null ? 'Xác nhận lịch phỏng vấn' : 'Cập nhật lịch phỏng vấn'),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDateLabel(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$day/$month/${value.year}';
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.schedule,
    required this.isSelected,
    required this.onTap,
    required this.onOpenJob,
  });

  final InterviewScheduleData schedule;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onOpenJob;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(schedule.status);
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
            border: Border.all(
              color: isSelected ? AppTheme.primaryBlue : const Color(0xFFE5E7EB),
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEAF2FF),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(schedule.companyLogo, style: const TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          schedule.title,
                          style: const TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          schedule.company,
                          style: const TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _statusLabel(schedule.status),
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
              const SizedBox(height: 12),
              Text(
                '${schedule.scheduledDate} • ${schedule.scheduledTime.substring(0, 5)}',
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 13,
                  color: Color(0xFF334155),
                ),
              ),
              if (schedule.location.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  schedule.location,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
              if (schedule.notes.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  schedule.notes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
              const SizedBox(height: 12),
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
        ),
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

class _NoSchedulesState extends StatelessWidget {
  const _NoSchedulesState({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          const Icon(Icons.event_busy_outlined, size: 40, color: Color(0xFF94A3B8)),
          const SizedBox(height: 12),
          const Text(
            'Chưa có lịch phỏng vấn nào',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Chọn một đơn ứng tuyển và đặt ngày giờ để lưu vào database.',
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
            const Icon(Icons.work_outline, size: 44, color: Color(0xFF94A3B8)),
            const SizedBox(height: 12),
            const Text(
              'Bạn chưa có đơn ứng tuyển nào',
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
              'Hãy ứng tuyển một công việc trước khi đặt lịch phỏng vấn.',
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

String _statusLabel(String status) {
  switch (status) {
    case 'scheduled':
      return 'Đã đặt';
    case 'rescheduled':
      return 'Đã đổi lịch';
    case 'completed':
      return 'Đã hoàn tất';
    case 'cancelled':
      return 'Đã huỷ';
    default:
      return 'Không rõ';
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'scheduled':
      return const Color(0xFF0F766E);
    case 'rescheduled':
      return const Color(0xFF2563EB);
    case 'completed':
      return const Color(0xFF16A34A);
    case 'cancelled':
      return const Color(0xFFDC2626);
    default:
      return const Color(0xFF64748B);
  }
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
