import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'applications_screen.dart';
import 'auth_guard.dart';
import 'filter_screen.dart';
import 'global_search_screen.dart';
import 'chat_list_screen.dart';
import 'job_detail_screen.dart';
import 'job_model.dart';
import 'notification_screen.dart';
import 'services/auth_service.dart';
import 'services/job_service.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.showBottomNavigationBar = true,
  });

  final bool showBottomNavigationBar;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedCategory = 'Tất cả';
  String _userDisplayName = 'Ứng viên';
  bool _isLoading = true;
  String? _loadError;

  List<JobData> _allJobs = <JobData>[];
  DashboardStats _stats = const DashboardStats(
    savedJobs: 0,
    appliedJobs: 0,
    profileCompleteness: 0,
  );

  final Set<int> _savingJobIds = <int>{};
  final Set<int> _applyingJobIds = <int>{};

  List<String> get _categories {
    final categories = _allJobs.map((job) => job.category).toSet().toList()..sort();
    return <String>['Tất cả', ...categories];
  }

  List<JobData> get _filteredJobs {
    final query = _searchQuery.toLowerCase();

    return _allJobs.where((job) {
      final matchesCategory = _selectedCategory == 'Tất cả' || job.category == _selectedCategory;
      final matchesSearch = query.isEmpty ||
          job.title.toLowerCase().contains(query) ||
          job.company.toLowerCase().contains(query) ||
          job.location.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        AuthService.getSavedUser(),
        JobService.fetchJobs(),
        JobService.fetchDashboardStats(),
      ]);

      if (!mounted) return;

      final user = results[0] as Map<String, dynamic>?;
      final jobs = results[1] as List<JobData>;
      final stats = results[2] as DashboardStats;
      final displayName = user?['name']?.toString().trim();

      setState(() {
        _userDisplayName = (displayName == null || displayName.isEmpty) ? 'Ứng viên' : displayName;
        _allJobs = jobs;
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleSave(JobData job) async {
    setState(() {
      _savingJobIds.add(job.id);
    });

    try {
      await JobService.toggleSavedJob(jobId: job.id, saved: !job.isSaved);
      await _refreshJobsAndStats();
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
        setState(() {
          _savingJobIds.remove(job.id);
        });
      }
    }
  }

  Future<void> _applyForJob(JobData job) async {
    if (job.isApplied) {
      return;
    }

    setState(() {
      _applyingJobIds.add(job.id);
    });

    try {
      await JobService.applyJob(jobId: job.id);
      await _refreshJobsAndStats();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ứng tuyển thành công'),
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
        setState(() {
          _applyingJobIds.remove(job.id);
        });
      }
    }
  }

  Future<void> _refreshJobsAndStats() async {
    final results = await Future.wait<dynamic>([
      JobService.fetchJobs(),
      JobService.fetchDashboardStats(),
    ]);

    if (!mounted) return;

    setState(() {
      _allJobs = results[0] as List<JobData>;
      _stats = results[1] as DashboardStats;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: Scaffold(
        backgroundColor: AppTheme.veryLightGray,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadDashboardData,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              children: [
                _buildHeader(context),
                const SizedBox(height: 16),
                _buildStatsRow(),
                const SizedBox(height: 12),
                _buildQuickActions(context),
                const SizedBox(height: 18),
                _buildSearchField(context),
                const SizedBox(height: 14),
                _buildCategories(),
                const SizedBox(height: 16),
                _buildResultCounter(),
                const SizedBox(height: 18),
                const Text(
                  'Việc làm đề xuất',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_loadError != null)
                  _ErrorState(
                    message: _loadError!,
                    onRetry: _loadDashboardData,
                  )
                else if (_filteredJobs.isEmpty)
                  const _EmptyJobsState()
                else
                  ..._filteredJobs.map(
                    (job) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: JobCard(
                        job: job,
                        isSaving: _savingJobIds.contains(job.id),
                        isApplying: _applyingJobIds.contains(job.id),
                        onSave: () => _toggleSave(job),
                        onApply: () => _applyForJob(job),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => JobDetailScreen(job: job),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: widget.showBottomNavigationBar
            ? NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                  if (index == 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => const ApplicationsScreen()),
                    );
                  } else if (index == 2) {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => const ChatListScreen()),
                    );
                  } else if (index == 3) {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                    );
                  }
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Trang chủ',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.assignment_outlined),
                    selectedIcon: Icon(Icons.assignment),
                    label: 'Đơn ứng tuyển',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.chat_bubble_outline),
                    selectedIcon: Icon(Icons.chat_bubble),
                    label: 'Tin nhắn',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Cá nhân',
                  ),
                ],
              )
            : null,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bảng điều khiển',
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF7E8793),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _userDisplayName,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none, color: Colors.black),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Saved Jobs',
            value: _stats.savedJobs.toString(),
            icon: Icons.bookmark_outline,
            color: const Color(0xFF1D4ED8),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            title: 'Applied Jobs',
            value: _stats.appliedJobs.toString(),
            icon: Icons.send_outlined,
            color: const Color(0xFF0F766E),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            title: 'Profile',
            value: '${_stats.profileCompleteness}%',
            icon: Icons.verified_user_outlined,
            color: const Color(0xFFB45309),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    Widget action(String label, IconData icon, String route) {
      return ActionChip(
        avatar: Icon(icon, size: 16, color: AppTheme.primaryBlue),
        label: Text(label),
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFE5E7EB)),
        onPressed: () => Navigator.pushNamed(context, route),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        action('Hot jobs', Icons.trending_up, '/trending-jobs'),
        action('Đề xuất', Icons.auto_awesome, '/recommended-jobs'),
        action('Công ty', Icons.business, '/companies-list'),
        action('Tìm nâng cao', Icons.manage_search, '/advanced-search'),
        action('Premium', Icons.workspace_premium, '/premium'),
        action('Hỗ trợ', Icons.help_outline, '/help-center'),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value.trim();
        });
      },
      decoration: InputDecoration(
        hintText: 'Tìm kiếm công việc',
        hintStyle: const TextStyle(
          fontFamily: 'sans-serif',
          color: Color(0xFFB2B2B2),
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: const Icon(Icons.search, color: Colors.black87),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_searchQuery.isNotEmpty)
              IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                icon: const Icon(Icons.close, color: Colors.black54),
              ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const FilterScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.tune, color: Colors.black87),
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const GlobalSearchScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.manage_search, color: Colors.black87),
            ),
          ],
        ),
        filled: true,
        fillColor: Colors.white,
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
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              selectedColor: AppTheme.primaryBlue,
              labelStyle: TextStyle(
                fontFamily: 'sans-serif',
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : const Color(0xFF4B5563),
              ),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryBlue : const Color(0xFFE5E7EB),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildResultCounter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Text(
        'Có ${_filteredJobs.length} công việc phù hợp',
        style: const TextStyle(
          fontFamily: 'sans-serif',
          fontWeight: FontWeight.w700,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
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

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          const Text(
            'Không thể tải dữ liệu dashboard',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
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
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}

class _EmptyJobsState extends StatelessWidget {
  const _EmptyJobsState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Text(
        'Không tìm thấy công việc phù hợp. Hãy thử từ khóa hoặc bộ lọc khác.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'sans-serif',
          fontWeight: FontWeight.w600,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.onSave,
    required this.onApply,
    this.onTap,
    this.isSaving = false,
    this.isApplying = false,
  });

  final JobData job;
  final VoidCallback onSave;
  final VoidCallback onApply;
  final VoidCallback? onTap;
  final bool isSaving;
  final bool isApplying;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEAF2FF),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      job.companyLogo,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    job.title,
                                    style: const TextStyle(
                                      fontFamily: 'sans-serif',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    job.company,
                                    style: const TextStyle(
                                      fontFamily: 'sans-serif',
                                      fontSize: 14,
                                      color: Color(0xFF7E8793),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: isSaving ? null : onSave,
                              icon: isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : Icon(
                                      job.isSaved ? Icons.bookmark : Icons.bookmark_border,
                                      color: job.isSaved ? AppTheme.primaryBlue : Colors.black54,
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          job.location,
                          style: const TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 13,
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
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      job.category,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: (job.isApplied || isApplying) ? null : onApply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: job.isApplied ? const Color(0xFF16A34A) : AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(110, 38),
                    ),
                    child: isApplying
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(job.isApplied ? 'Đã ứng tuyển' : 'Ứng tuyển'),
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
