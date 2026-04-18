import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../job_model.dart';
import 'auth_service.dart';

class DashboardStats {
  const DashboardStats({
    required this.savedJobs,
    required this.appliedJobs,
    required this.profileCompleteness,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      savedJobs: _toInt(json['savedJobs']),
      appliedJobs: _toInt(json['appliedJobs']),
      profileCompleteness: _toInt(json['profileCompleteness']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  final int savedJobs;
  final int appliedJobs;
  final int profileCompleteness;
}

class JobService {
  static const Duration _timeout = Duration(seconds: AppConfig.requestTimeoutSeconds);

  static Future<List<JobData>> fetchJobs() async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/jobs'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải danh sách công việc').toString());
    }

    final data = json['data'];
    if (data is! List) return <JobData>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(JobData.fromJson)
        .toList();
  }

  static Future<List<JobData>> fetchSavedJobs() async {
    final jobs = await fetchJobs();
    return jobs.where((job) => job.isSaved).toList();
  }

  static Future<List<JobData>> fetchAppliedJobs() async {
    final jobs = await fetchJobs();
    return jobs.where((job) => job.isApplied).toList();
  }

  static Future<JobData?> fetchJobById(int jobId) async {
    final jobs = await fetchJobs();
    for (final job in jobs) {
      if (job.id == jobId) {
        return job;
      }
    }
    return null;
  }

  static Future<DashboardStats> fetchDashboardStats() async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/dashboard/stats'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải thống kê').toString());
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      return const DashboardStats(savedJobs: 0, appliedJobs: 0, profileCompleteness: 0);
    }

    return DashboardStats.fromJson(data);
  }

  static Future<void> toggleSavedJob({
    required int jobId,
    required bool saved,
  }) async {
    final response = await http
        .post(
          Uri.parse('${AuthService.baseUrl}/jobs/$jobId/save'),
          headers: await _authHeaders(),
          body: jsonEncode({'saved': saved}),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể cập nhật trạng thái lưu').toString());
    }
  }

  static Future<void> applyJob({
    required int jobId,
  }) async {
    final response = await http
        .post(
          Uri.parse('${AuthService.baseUrl}/jobs/$jobId/apply'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể ứng tuyển công việc').toString());
    }
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getSavedToken();
    if (token == null || token.isEmpty) {
      throw Exception('Phiên đăng nhập đã hết. Vui lòng đăng nhập lại.');
    }

    return <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _parseMap(String source) {
    try {
      final data = jsonDecode(source);
      if (data is Map<String, dynamic>) {
        return data;
      }
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }
}
