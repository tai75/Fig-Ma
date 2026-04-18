import 'package:flutter/material.dart';

import 'services/company_service.dart';

class CompanyProfileScreen extends StatefulWidget {
  final int? companyId;
  final String companyName;

  const CompanyProfileScreen({
    Key? key,
    this.companyId,
    this.companyName = 'Tech Corp',
  }) : super(key: key);

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  Future<CompanyProfileData>? _futureProfile;
  CompanyProfileData? _profile;
  bool _isTogglingFollow = false;

  @override
  void initState() {
    super.initState();
    if ((widget.companyId ?? 0) > 0) {
      _futureProfile = _loadProfile();
    }
  }

  Future<CompanyProfileData> _loadProfile() async {
    final profile = await CompanyService.fetchCompanyProfile(widget.companyId!);
    _profile = profile;
    return profile;
  }

  @override
  Widget build(BuildContext context) {
    if ((widget.companyId ?? 0) <= 0) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Hồ sơ công ty'),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Chưa có company id cho ${widget.companyName}. Mở hồ sơ công ty từ một tin tuyển dụng có dữ liệu thật để xem chi tiết.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ công ty'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _futureProfile = _loadProfile();
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<CompanyProfileData>(
        future: _futureProfile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _futureProfile = _loadProfile();
                        });
                      },
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = snapshot.data!;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: Colors.blue[50],
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          profile.logo,
                          style: const TextStyle(fontSize: 36, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(profile.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('${_formatCount(profile.followerCount)} theo dõi', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat(profile.jobCount.toString(), 'Công việc'),
                      _buildStat(profile.averageRating.toStringAsFixed(1), 'Đánh giá'),
                      _buildStat(profile.companySize.isEmpty ? '-' : profile.companySize, 'Nhân viên'),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Về công ty', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(
                        profile.description.isEmpty ? 'Chưa có mô tả công ty.' : profile.description,
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Thông tin liên hệ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _buildContactRow('📍', profile.location.isEmpty ? 'Chưa cập nhật' : profile.location),
                      _buildContactRow('🌐', profile.website.isEmpty ? 'Chưa cập nhật' : profile.website),
                      _buildContactRow('📧', profile.contactEmail.isEmpty ? 'Chưa cập nhật' : profile.contactEmail),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _isTogglingFollow
              ? null
              : () async {
                  final current = _profile;
                  if (current == null) return;

                  setState(() {
                    _isTogglingFollow = true;
                  });

                  try {
                    final result = await CompanyService.setFollowCompany(
                      companyId: current.id,
                      follow: !current.isFollowing,
                    );
                    if (!mounted) return;
                    setState(() {
                      _profile = current.copyWith(
                        isFollowing: result.isFollowing,
                        followerCount: result.followerCount,
                      );
                      _futureProfile = Future<CompanyProfileData>.value(_profile);
                    });
                  } catch (err) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(err.toString().replaceFirst('Exception: ', ''))),
                    );
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isTogglingFollow = false;
                      });
                    }
                  }
                },
          child: Text(_profile?.isFollowing == true ? 'Bỏ theo dõi công ty' : 'Theo dõi công ty'),
        ),
      ),
    );
  }

  String _formatCount(int value) {
    if (value >= 1000) {
      final short = (value / 1000).toStringAsFixed(1);
      return '${short}K';
    }
    return value.toString();
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildContactRow(String icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
