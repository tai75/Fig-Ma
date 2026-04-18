import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_service.dart';

class CompanyProfileData {
  const CompanyProfileData({
    required this.id,
    required this.name,
    required this.logo,
    required this.industry,
    required this.companySize,
    required this.location,
    required this.website,
    required this.contactEmail,
    required this.description,
    required this.jobCount,
    required this.averageRating,
    required this.reviewCount,
    required this.followerCount,
    required this.isFollowing,
  });

  factory CompanyProfileData.fromJson(Map<String, dynamic> json) {
    return CompanyProfileData(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      logo: (json['logo'] ?? '🏢').toString(),
      industry: (json['industry'] ?? '').toString(),
      companySize: (json['companySize'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      website: (json['website'] ?? '').toString(),
      contactEmail: (json['contactEmail'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      jobCount: _toInt(json['jobCount']),
      averageRating: _toDouble(json['averageRating']),
      reviewCount: _toInt(json['reviewCount']),
      followerCount: _toInt(json['followerCount']),
      isFollowing: _toBool(json['isFollowing']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final normalized = value?.toString().toLowerCase();
    return normalized == 'true' || normalized == '1';
  }

  final int id;
  final String name;
  final String logo;
  final String industry;
  final String companySize;
  final String location;
  final String website;
  final String contactEmail;
  final String description;
  final int jobCount;
  final double averageRating;
  final int reviewCount;
  final int followerCount;
  final bool isFollowing;

  CompanyProfileData copyWith({
    int? followerCount,
    bool? isFollowing,
  }) {
    return CompanyProfileData(
      id: id,
      name: name,
      logo: logo,
      industry: industry,
      companySize: companySize,
      location: location,
      website: website,
      contactEmail: contactEmail,
      description: description,
      jobCount: jobCount,
      averageRating: averageRating,
      reviewCount: reviewCount,
      followerCount: followerCount ?? this.followerCount,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}

class CompanyService {
  static const Duration _timeout = Duration(seconds: AppConfig.requestTimeoutSeconds);

  static Future<CompanyProfileData> fetchCompanyProfile(int companyId) async {
    final response = await http
        .get(
          Uri.parse('${AuthService.baseUrl}/companies/$companyId/profile'),
          headers: await _authHeaders(),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể tải hồ sơ công ty').toString());
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Dữ liệu hồ sơ công ty không hợp lệ');
    }

    return CompanyProfileData.fromJson(data);
  }

  static Future<CompanyFollowResult> setFollowCompany({
    required int companyId,
    required bool follow,
  }) async {
    final response = await http
        .post(
          Uri.parse('${AuthService.baseUrl}/companies/$companyId/follow'),
          headers: await _authHeaders(),
          body: jsonEncode({'follow': follow}),
        )
        .timeout(_timeout);

    final json = _parseMap(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception((json['message'] ?? 'Không thể cập nhật theo dõi công ty').toString());
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Dữ liệu theo dõi công ty không hợp lệ');
    }

    return CompanyFollowResult(
      companyId: companyId,
      followerCount: CompanyProfileData._toInt(data['followerCount']),
      isFollowing: CompanyProfileData._toBool(data['isFollowing']),
    );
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

class CompanyFollowResult {
  const CompanyFollowResult({
    required this.companyId,
    required this.followerCount,
    required this.isFollowing,
  });

  final int companyId;
  final int followerCount;
  final bool isFollowing;
}
