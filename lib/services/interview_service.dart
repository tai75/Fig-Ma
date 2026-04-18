import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_service.dart';

class InterviewScheduleData {
  const InterviewScheduleData({
    required this.scheduleId,
    required this.applicationId,
    required this.jobId,
    required this.companyLogo,
    required this.title,
    required this.company,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.timezone,
    required this.location,
    required this.meetingLink,
    required this.notes,
    required this.status,
    required this.applicationStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InterviewScheduleData.fromJson(Map<String, dynamic> json) {
    return InterviewScheduleData(
      scheduleId: _toInt(json['scheduleId']),
      applicationId: _toInt(json['applicationId']),
      jobId: _toInt(json['jobId']),
      companyLogo: (json['companyLogo'] ?? '🏢').toString(),
      title: (json['title'] ?? '').toString(),
      company: (json['company'] ?? '').toString(),
      scheduledDate: (json['scheduledDate'] ?? '').toString(),
      scheduledTime: (json['scheduledTime'] ?? '').toString(),
      timezone: (json['timezone'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      meetingLink: (json['meetingLink'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      status: (json['status'] ?? 'scheduled').toString(),
      applicationStatus: (json['applicationStatus'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
      updatedAt: (json['updatedAt'] ?? '').toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  final int scheduleId;
  final int applicationId;
  final int jobId;
  final String companyLogo;
  final String title;
  final String company;
  final String scheduledDate;
  final String scheduledTime;
  final String timezone;
  final String location;
  final String meetingLink;
  final String notes;
  final String status;
  final String applicationStatus;
  final String createdAt;
  final String updatedAt;
}

class InterviewService {
  static const Duration _timeout = Duration(seconds: AppConfig.requestTimeoutSeconds);

  static Future<List<InterviewScheduleData>> fetchInterviewSchedules() async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/interview-schedules'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải lịch phỏng vấn').toString());
    }

    final data = json['data'];
    if (data is! List) return <InterviewScheduleData>[];

    return data.whereType<Map<String, dynamic>>().map(InterviewScheduleData.fromJson).toList();
  }

  static Future<InterviewScheduleData> saveInterviewSchedule({
    required int jobId,
    required String scheduledDate,
    required String scheduledTime,
    String? timezone,
    String? location,
    String? meetingLink,
    String? notes,
  }) async {
    final response = await http
        .post(
          Uri.parse('${AuthService.baseUrl}/interview-schedules'),
          headers: await _authHeaders(),
          body: jsonEncode({
            'jobId': jobId,
            'scheduledDate': scheduledDate,
            'scheduledTime': scheduledTime,
            'timezone': timezone,
            'location': location,
            'meetingLink': meetingLink,
            'notes': notes,
          }),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể lưu lịch phỏng vấn').toString());
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Dữ liệu lịch phỏng vấn không hợp lệ');
    }

    return InterviewScheduleData.fromJson(data);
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
