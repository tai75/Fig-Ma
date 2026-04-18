import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../job_model.dart';
import 'auth_service.dart';
import 'job_service.dart';

class SavedSearchData {
  const SavedSearchData({
    required this.id,
    required this.name,
    required this.keyword,
    required this.location,
    required this.category,
    required this.salaryRange,
    required this.notifyOnNewJob,
    required this.createdAt,
  });

  factory SavedSearchData.fromJson(Map<String, dynamic> json) {
    return SavedSearchData(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      keyword: (json['keyword'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      salaryRange: (json['salaryRange'] ?? '').toString(),
      notifyOnNewJob: _toBool(json['notifyOnNewJob']),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final normalized = value?.toString().toLowerCase();
    return normalized == 'true' || normalized == '1';
  }

  final int id;
  final String name;
  final String keyword;
  final String location;
  final String category;
  final String salaryRange;
  final bool notifyOnNewJob;
  final String createdAt;
}

class SupportTicketData {
  const SupportTicketData({
    required this.id,
    required this.category,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory SupportTicketData.fromJson(Map<String, dynamic> json) {
    return SupportTicketData(
      id: _toInt(json['id']),
      category: (json['category'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  final int id;
  final String category;
  final String subject;
  final String message;
  final String status;
  final String createdAt;
}

class FeatureService {
  static const Duration _timeout = Duration(seconds: AppConfig.requestTimeoutSeconds);

  static Future<List<JobData>> searchJobs({
    String? keyword,
    String? location,
    String? salary,
    String? category,
    String? experience,
    String? employmentTypes,
    double? minSalary,
    double? maxSalary,
  }) async {
    try {
      final uri = Uri.parse('${AuthService.baseUrl}/jobs/search').replace(
        queryParameters: <String, String>{
          if ((keyword ?? '').trim().isNotEmpty) 'keyword': keyword!.trim(),
          if ((location ?? '').trim().isNotEmpty) 'location': location!.trim(),
          if ((salary ?? '').trim().isNotEmpty) 'salary': salary!.trim(),
          if ((category ?? '').trim().isNotEmpty) 'category': category!.trim(),
          if ((experience ?? '').trim().isNotEmpty) 'experience': experience!.trim(),
          if ((employmentTypes ?? '').trim().isNotEmpty) 'employmentTypes': employmentTypes!.trim(),
          if (minSalary != null) 'minSalary': minSalary.toStringAsFixed(0),
          if (maxSalary != null) 'maxSalary': maxSalary.toStringAsFixed(0),
        },
      );

      final response = await http.get(uri, headers: await _authHeaders()).timeout(_timeout);
      final json = _parseMap(response.body);
      if (response.statusCode == 200 && json['success'] == true) {
        final data = json['data'];
        if (data is List) {
          return data.whereType<Map<String, dynamic>>().map(JobData.fromJson).toList();
        }
      }
    } catch (_) {
      // Fallback below.
    }

    final jobs = await JobService.fetchJobs();
    return jobs.where((job) {
      final normalizedKeyword = (keyword ?? '').trim().toLowerCase();
      final normalizedLocation = (location ?? '').trim().toLowerCase();
      final normalizedSalary = (salary ?? '').trim().toLowerCase();
      final normalizedCategory = (category ?? '').trim().toLowerCase();
      final normalizedExperience = (experience ?? '').trim().toLowerCase();

      final title = job.title.toLowerCase();
      final company = job.company.toLowerCase();
      final rowLocation = job.location.toLowerCase();
      final rowSalary = job.salary.toLowerCase();
      final rowCategory = job.category.toLowerCase();
      final combinedExperienceText = '$title $rowCategory';

      if (normalizedKeyword.isNotEmpty &&
          ![title, company, rowLocation, rowCategory].any((value) => value.contains(normalizedKeyword))) {
        return false;
      }

      final isHcmFilter = normalizedLocation == 'tp.hcm' || normalizedLocation == 'tp hcm' || normalizedLocation == 'hcm';
      if (normalizedLocation.isNotEmpty && normalizedLocation != 'toàn quốc') {
        if (isHcmFilter) {
          if (!rowLocation.contains('hồ chí minh') && !rowLocation.contains('ho chi minh') && !rowLocation.contains('hcm')) {
            return false;
          }
        } else if (!rowLocation.contains(normalizedLocation)) {
          return false;
        }
      }

      if (normalizedExperience.isNotEmpty) {
        final isMatch = () {
          if (normalizedExperience == 'không yêu cầu' || normalizedExperience == '0-1 năm') {
            return combinedExperienceText.contains('junior') ||
                combinedExperienceText.contains('fresher') ||
                combinedExperienceText.contains('intern') ||
                combinedExperienceText.contains('entry');
          }
          if (normalizedExperience == '1-3 năm') {
            return combinedExperienceText.contains('mid') || combinedExperienceText.contains('junior');
          }
          if (normalizedExperience == '3-5 năm' || normalizedExperience == '5+ năm') {
            return combinedExperienceText.contains('senior') ||
                combinedExperienceText.contains('lead') ||
                combinedExperienceText.contains('manager') ||
                combinedExperienceText.contains('principal');
          }
          return combinedExperienceText.contains(normalizedExperience);
        }();

        if (!isMatch) {
          return false;
        }
      }

      double? salaryMin;
      double? salaryMax;
      final salaryNumbers = RegExp(r'\d[\d.,]*').allMatches(rowSalary).map((m) => m.group(0)!).toList();
      if (salaryNumbers.isNotEmpty) {
        final parsed = salaryNumbers
            .map((value) {
              final cleaned = value.replaceAll(RegExp(r'[,\.](?=\d{3}(\D|$))'), '');
              final normalized = cleaned.replaceAll(',', '.');
              return double.tryParse(normalized);
            })
            .whereType<double>()
            .toList();
        if (parsed.isNotEmpty) {
          final normalized = parsed.any((v) => v > 1000) ? parsed.map((v) => v / 1000000).toList() : parsed;
          salaryMin = normalized.first;
          salaryMax = normalized.length > 1 ? normalized[1] : normalized.first;
        }
      }

      if (minSalary != null || maxSalary != null) {
        if (salaryMin == null || salaryMax == null) {
          return false;
        }
        final filterMin = minSalary ?? salaryMin;
        final filterMax = maxSalary ?? salaryMax;
        if (salaryMax < filterMin || salaryMin > filterMax) {
          return false;
        }
      }

      if (normalizedSalary.isNotEmpty && minSalary == null && maxSalary == null && !rowSalary.contains(normalizedSalary)) {
        return false;
      }

      if (normalizedCategory.isNotEmpty && !rowCategory.contains(normalizedCategory)) {
        return false;
      }

      return true;
    }).toList();
  }

  static Future<List<SavedSearchData>> fetchSavedSearches() async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/saved-searches'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải tìm kiếm đã lưu').toString());
    }

    final data = json['data'];
    if (data is! List) return <SavedSearchData>[];

    return data.whereType<Map<String, dynamic>>().map(SavedSearchData.fromJson).toList();
  }

  static Future<void> createSavedSearch({
    required String name,
    String? keyword,
    String? location,
    String? category,
    String? salaryRange,
    bool notifyOnNewJob = true,
  }) async {
    final response = await http
        .post(
          Uri.parse('${AuthService.baseUrl}/saved-searches'),
          headers: await _authHeaders(),
          body: jsonEncode({
            'name': name,
            'keyword': keyword,
            'location': location,
            'category': category,
            'salaryRange': salaryRange,
            'notifyOnNewJob': notifyOnNewJob,
          }),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 201 && response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể lưu tìm kiếm').toString());
    }
  }

  static Future<void> deleteSavedSearch(int id) async {
    final response = await http
        .delete(
          Uri.parse('${AuthService.baseUrl}/saved-searches/$id'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể xóa tìm kiếm đã lưu').toString());
    }
  }

  static Future<List<SupportTicketData>> fetchSupportTickets() async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/support/tickets'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải yêu cầu hỗ trợ').toString());
    }

    final data = json['data'];
    if (data is! List) return <SupportTicketData>[];

    return data.whereType<Map<String, dynamic>>().map(SupportTicketData.fromJson).toList();
  }

  static Future<void> submitSupportTicket({
    required String category,
    required String subject,
    required String message,
  }) async {
    final response = await http
        .post(
          Uri.parse('${AuthService.baseUrl}/support/tickets'),
          headers: await _authHeaders(),
          body: jsonEncode({
            'category': category,
            'subject': subject,
            'message': message,
          }),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 201 && response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể gửi yêu cầu hỗ trợ').toString());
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