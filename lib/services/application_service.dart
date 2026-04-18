import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_service.dart';

class ApplicationData {
  const ApplicationData({
    required this.applicationId,
    required this.jobId,
    required this.companyLogo,
    required this.title,
    required this.company,
    required this.location,
    required this.salary,
    required this.category,
    required this.status,
    required this.appliedAt,
    required this.updatedAt,
  });

  factory ApplicationData.fromJson(Map<String, dynamic> json) {
    return ApplicationData(
      applicationId: _toInt(json['applicationId']),
      jobId: _toInt(json['jobId']),
      companyLogo: (json['companyLogo'] ?? '🏢').toString(),
      title: (json['title'] ?? '').toString(),
      company: (json['company'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      salary: (json['salary'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      appliedAt: (json['appliedAt'] ?? '').toString(),
      updatedAt: (json['updatedAt'] ?? '').toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  final int applicationId;
  final int jobId;
  final String companyLogo;
  final String title;
  final String company;
  final String location;
  final String salary;
  final String category;
  final String status;
  final String appliedAt;
  final String updatedAt;
}

class ApplicationTimelineEvent {
  const ApplicationTimelineEvent({
    required this.status,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.completed,
  });

  factory ApplicationTimelineEvent.fromJson(Map<String, dynamic> json) {
    return ApplicationTimelineEvent(
      status: (json['status'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      timestamp: (json['timestamp'] ?? '').toString(),
      completed: _toBool(json['completed']),
    );
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final normalized = value?.toString().toLowerCase();
    return normalized == 'true' || normalized == '1';
  }

  final String status;
  final String title;
  final String description;
  final String timestamp;
  final bool completed;
}

class ApplicationTimelineData {
  const ApplicationTimelineData({
    required this.application,
    required this.timeline,
  });

  factory ApplicationTimelineData.fromJson(Map<String, dynamic> json) {
    final applicationJson = json['application'];
    final application = applicationJson is Map<String, dynamic>
        ? ApplicationData.fromJson(applicationJson)
        : ApplicationData(
            applicationId: _toInt(json['applicationId']),
            jobId: _toInt(json['jobId']),
            companyLogo: '🏢',
            title: '',
            company: (json['companyName'] ?? '').toString(),
            location: '',
            salary: '',
            category: '',
            status: (json['status'] ?? 'pending').toString(),
            appliedAt: (json['appliedAt'] ?? '').toString(),
            updatedAt: (json['updatedAt'] ?? '').toString(),
          );

    final timelineData = json['timeline'];
    final timeline = timelineData is List
        ? timelineData
            .whereType<Map<String, dynamic>>()
            .map(ApplicationTimelineEvent.fromJson)
            .toList()
        : <ApplicationTimelineEvent>[];

    return ApplicationTimelineData(application: application, timeline: timeline);
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  final ApplicationData application;
  final List<ApplicationTimelineEvent> timeline;
}

class ApplicationInsightData {
  const ApplicationInsightData({
    required this.context,
    required this.insight,
  });

  factory ApplicationInsightData.fromJson(Map<String, dynamic> json) {
    final contextJson = json['context'];
    final insightJson = json['insight'];
    return ApplicationInsightData(
      context: contextJson is Map<String, dynamic> ? contextJson : <String, dynamic>{},
      insight: insightJson is Map<String, dynamic> ? insightJson : <String, dynamic>{},
    );
  }

  final Map<String, dynamic> context;
  final Map<String, dynamic> insight;
}

class ApplicationService {
  static const Duration _timeout = Duration(seconds: AppConfig.requestTimeoutSeconds);

  static Future<List<ApplicationData>> fetchApplications() async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/applications'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải đơn ứng tuyển').toString());
    }

    final data = json['data'];
    if (data is! List) return <ApplicationData>[];

    return data.whereType<Map<String, dynamic>>().map(ApplicationData.fromJson).toList();
  }

  static Future<ApplicationTimelineData> fetchApplicationTimeline(int jobId) async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/applications/$jobId/timeline'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải dòng thời gian ứng tuyển').toString());
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Dữ liệu dòng thời gian không hợp lệ');
    }

    return ApplicationTimelineData.fromJson(data);
  }

  static Future<ApplicationInsightData> fetchApplicationInsight(int jobId) async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/applications/$jobId/insight'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải gợi ý AI').toString());
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Dữ liệu gợi ý AI không hợp lệ');
    }

    return ApplicationInsightData.fromJson(data);
  }

  static Future<void> withdrawApplication(int jobId) async {
    final response = await http
        .patch(
          Uri.parse('${AuthService.baseUrl}/applications/$jobId/withdraw'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể rút đơn ứng tuyển').toString());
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
