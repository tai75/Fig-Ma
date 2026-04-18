import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

/// Service quản lý authentication và API
/// 
/// - Hỗ trợ chế độ mock data (useMockData = true)
/// - Hỗ trợ gọi backend thật (useMockData = false)
/// - Mock data có định dạng giống API thật
class AuthService {
  // ===== CẤU HÌNH =====
  static bool useMockData = AppConfig.useMockData;
  static String baseUrl = AppConfig.apiBaseUrl;
  static const Duration mockDelay = Duration(
    seconds: AppConfig.mockApiDelaySeconds,
  );
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _profileSetupPendingPrefix = 'profile_setup_pending_';
  static const String _profileSetupCompletedPrefix = 'profile_setup_completed_';

  // ===== LOGIN =====
  /// Gọi API login
  /// 
  /// Response success:
  /// {
  ///   "success": true,
  ///   "message": "Login thành công",
  ///   "data": {
  ///     "id": 1,
  ///     "name": "Test User",
  ///     "email": "admin@gmail.com",
  ///     "token": "fake_token_123"
  ///   }
  /// }
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    if (useMockData) {
      return _mockLogin(email, password);
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      if (response.statusCode == 200) {
        return _parseResponse(response);
      }

      if (response.statusCode == 401) {
        return {
          'success': false,
          'message': 'Email hoặc mật khẩu không đúng',
        };
      }

      return _parseResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi kết nối: ${e.toString()}',
      };
    }
  }

  // ===== FORGOT PASSWORD =====
  /// Gọi API quên mật khẩu
  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    if (useMockData) {
      return _mockForgotPassword(email);
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      return _parseResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi kết nối: ${e.toString()}',
      };
    }
  }

  // ===== REGISTER =====
  /// Gọi API register
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (useMockData) {
      return _mockRegister(name, email, password);
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_name': name,
          'email': email,
          'password': password,
        }),
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      if (response.statusCode == 200) {
        return _parseResponse(response);
      }

      if (response.statusCode == 401) {
        return {
          'success': false,
          'message': 'Đăng ký thất bại do thông tin xác thực không hợp lệ',
        };
      }

      return _parseResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi kết nối: ${e.toString()}',
      };
    }
  }

  // ===== GET USER PROFILE =====
  /// Gọi API lấy profile người dùng
  static Future<Map<String, dynamic>> getUserProfile({
    required String token,
  }) async {
    if (useMockData) {
      return _mockGetUserProfile();
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      return _parseResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi kết nối: ${e.toString()}',
      };
    }
  }

  // ===== UPDATE PROFILE =====
  /// Gọi API cập nhật profile
  static Future<Map<String, dynamic>> updateProfile({
    required String token,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? bio,
    String? resumeUrl,
  }) async {
    if (useMockData) {
      return _mockUpdateProfile(name, email, phone, address, bio, resumeUrl);
    }

    final Map<String, dynamic> payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (email != null) payload['email'] = email;
    if (phone != null) payload['phone'] = phone;
    if (address != null) payload['address'] = address;
    if (bio != null) payload['bio'] = bio;
    if (resumeUrl != null) payload['resumeUrl'] = resumeUrl;

    if (payload.isEmpty) {
      return {
        'success': false,
        'message': 'Không có dữ liệu để cập nhật',
      };
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/user/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      final parsed = _parseResponse(response);
      if (parsed['success'] == true) {
        await _syncLocalUserFromProfileResponse(parsed['data']);
      }
      return parsed;
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi kết nối: ${e.toString()}',
      };
    }
  }

  // ===== LOGOUT =====
  /// Gọi API logout
  static Future<Map<String, dynamic>> logout({
    required String token,
  }) async {
    if (useMockData) {
      return _mockLogout();
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));

      return _parseResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi kết nối: ${e.toString()}',
      };
    }
  }

  /// Kiểm tra trạng thái đăng nhập
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  /// Lấy token đã lưu
  static Future<String?> getSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Lấy profile user hiện tại bằng token đã lưu
  static Future<Map<String, dynamic>> getCurrentUserProfile() async {
    final token = await getSavedToken();
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Phiên đăng nhập đã hết. Vui lòng đăng nhập lại.',
      };
    }

    final response = await getUserProfile(token: token);
    if (response['success'] == true) {
      await _syncLocalUserFromProfileResponse(response['data']);
    }
    return response;
  }

  /// Cập nhật profile user hiện tại bằng token đã lưu
  static Future<Map<String, dynamic>> updateCurrentUserProfile({
    String? name,
    String? email,
    String? phone,
    String? address,
    String? bio,
    String? resumeUrl,
  }) async {
    final token = await getSavedToken();
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Phiên đăng nhập đã hết. Vui lòng đăng nhập lại.',
      };
    }

    return updateProfile(
      token: token,
      name: name,
      email: email,
      phone: phone,
      address: address,
      bio: bio,
      resumeUrl: resumeUrl,
    );
  }

  /// Lấy thông tin user đã lưu trong local storage
  static Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null || userJson.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(userJson);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Lưu dữ liệu auth từ response login/register
  static Future<void> saveAuthFromResponse(Map<String, dynamic> response) async {
    if (response['success'] != true) return;
    final data = response['data'];
    if (data is! Map<String, dynamic>) return;

    final token = data['token']?.toString();
    if (token == null || token.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(data));
    await _updateProfileSetupFlagsFromProfileData(data);
  }

  static Future<void> refreshProfileSetupStateFromServer() async {
    final token = await getSavedToken();
    if (token == null || token.isEmpty) return;

    final response = await getUserProfile(token: token);
    if (response['success'] == true) {
      await _syncLocalUserFromProfileResponse(response['data']);
    }
  }

  static Future<void> _syncLocalUserFromProfileResponse(dynamic data) async {
    if (data is! Map<String, dynamic>) return;

    final prefs = await SharedPreferences.getInstance();
    final existingUserJson = prefs.getString(_userKey);

    String? token;
    if (existingUserJson != null && existingUserJson.isNotEmpty) {
      try {
        final existingUser = jsonDecode(existingUserJson);
        if (existingUser is Map<String, dynamic>) {
          token = existingUser['token']?.toString();
        }
      } catch (_) {
        // Ignore invalid local user json and rebuild from fresh profile data.
      }
    }

    token ??= prefs.getString(_tokenKey);

    final merged = <String, dynamic>{
      'id': data['id'],
      'name': data['name'],
      'email': data['email'],
      'phone': data['phone'] ?? '',
      'address': data['address'] ?? '',
      'bio': data['bio'] ?? '',
      'resumeUrl': data['resumeUrl'] ?? '',
      'profileSetupCompleted': data['profileSetupCompleted'] ?? false,
      'token': token,
    };

    await prefs.setString(_userKey, jsonEncode(merged));
    await _updateProfileSetupFlagsFromProfileData(merged);
  }

  static Future<bool> shouldOpenProfileSetup() async {
    final prefs = await SharedPreferences.getInstance();
    final user = await getSavedUser();
    final userId = _extractUserId(user);

    final completedFromUser = _readBool(user?['profileSetupCompleted']);
    if (completedFromUser == true) {
      await prefs.setBool(_profileSetupPendingKeyFor(userId ?? '0'), false);
      if (userId != null) {
        await prefs.setBool(_profileSetupCompletedKeyFor(userId), true);
      }
      return false;
    }

    if (userId != null) {
      final completed = prefs.getBool(_profileSetupCompletedKeyFor(userId)) ?? false;
      if (completed) {
        return false;
      }

      final pending = prefs.getBool(_profileSetupPendingKeyFor(userId)) ?? false;
      if (pending) {
        return true;
      }
    }

    return !_hasCoreProfileData(user);
  }

  static Future<void> markProfileSetupCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    final user = await getSavedUser();
    final userId = _extractUserId(user);
    if (userId == null) return;

    final token = await getSavedToken();
    if (token != null && token.isNotEmpty) {
      try {
        await http.post(
          Uri.parse('$baseUrl/user/profile/setup-complete'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(Duration(seconds: AppConfig.requestTimeoutSeconds));
      } catch (_) {
        // Keep local state even if the network update fails.
      }
    }

    await prefs.setBool(_profileSetupPendingKeyFor(userId), false);
    await prefs.setBool(_profileSetupCompletedKeyFor(userId), true);

    final updatedUser = <String, dynamic>{
      ...?user,
      'profileSetupCompleted': true,
    };
    await prefs.setString(_userKey, jsonEncode(updatedUser));
  }

  static Future<void> markProfileSetupPending() async {
    final prefs = await SharedPreferences.getInstance();
    final user = await getSavedUser();
    final userId = _extractUserId(user);
    if (userId == null) return;

    await prefs.setBool(_profileSetupPendingKeyFor(userId), true);
    await prefs.setBool(_profileSetupCompletedKeyFor(userId), false);
  }

  static Future<void> clearProfileSetupFlags() async {
    final prefs = await SharedPreferences.getInstance();
    final user = await getSavedUser();
    final userId = _extractUserId(user);
    if (userId == null) return;

    await prefs.remove(_profileSetupPendingKeyFor(userId));
    await prefs.remove(_profileSetupCompletedKeyFor(userId));
  }

  static Future<void> _updateProfileSetupFlagsFromProfileData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = _extractUserId(data);
    if (userId == null) return;

    final completed = _readBool(data['profileSetupCompleted']) ?? false;

    if (completed) {
      await prefs.setBool(_profileSetupPendingKeyFor(userId), false);
      await prefs.setBool(_profileSetupCompletedKeyFor(userId), true);
      return;
    }

    if (_hasCoreProfileData(data)) {
      await prefs.setBool(_profileSetupPendingKeyFor(userId), false);
      await prefs.setBool(_profileSetupCompletedKeyFor(userId), true);
      return;
    }

    await prefs.setBool(_profileSetupPendingKeyFor(userId), true);
    await prefs.setBool(_profileSetupCompletedKeyFor(userId), false);
  }

  static bool _hasCoreProfileData(Map<String, dynamic>? user) {
    if (user == null) return false;

    final name = _firstNonEmpty(user, ['name', 'full_name']);
    final email = _firstNonEmpty(user, ['email']);
    final phone = _firstNonEmpty(user, ['phone']);
    final address = _firstNonEmpty(user, ['address']);

    return name.isNotEmpty && email.isNotEmpty && phone.isNotEmpty && address.isNotEmpty;
  }

  static String _firstNonEmpty(Map<String, dynamic> user, List<String> keys) {
    for (final key in keys) {
      final value = user[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  static String? _extractUserId(Map<String, dynamic>? user) {
    if (user == null) return null;
    final value = user['id']?.toString().trim() ?? '';
    return value.isEmpty ? null : value;
  }

  static bool? _readBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final normalized = value?.toString().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
    return null;
  }

  static String _profileSetupPendingKeyFor(String userId) {
    return '$_profileSetupPendingPrefix$userId';
  }

  static String _profileSetupCompletedKeyFor(String userId) {
    return '$_profileSetupCompletedPrefix$userId';
  }

  /// Xóa phiên đăng nhập cục bộ
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  /// Đăng xuất hoàn chỉnh (gọi API + clear local session)
  static Future<Map<String, dynamic>> logoutCurrentUser() async {
    final token = await getSavedToken();
    Map<String, dynamic> response;

    if (token == null || token.isEmpty) {
      response = {
        'success': true,
        'message': 'Đã đăng xuất',
      };
    } else {
      response = await logout(token: token);
    }

    await clearSession();
    return response;
  }

  // ===== MOCK DATA METHODS =====

  /// Mock login - trả về dữ liệu giả
  static Future<Map<String, dynamic>> _mockLogin(
    String email,
    String password,
  ) async {
    // Giả lập delay mạng
    await Future.delayed(mockDelay);

    // Kiểm tra tài khoản test
    if (email == 'admin@gmail.com' && password == '123456') {
      return {
        'success': true,
        'message': 'Đăng nhập thành công',
        'data': {
          'id': 1,
          'name': 'Admin User',
          'email': 'admin@gmail.com',
          'phone': '0912345678',
          'address': 'Hà Nội',
          'token': 'fake_token_admin_${DateTime.now().millisecondsSinceEpoch}',
          'profileImage': null,
        }
      };
    }

    // Tài khoản test khác
    if (email == 'user@example.com' && password == '123456') {
      return {
        'success': true,
        'message': 'Đăng nhập thành công',
        'data': {
          'id': 2,
          'name': 'Test User',
          'email': 'user@example.com',
          'phone': '0987654321',
          'address': 'TP.HCM',
          'token': 'fake_token_user_${DateTime.now().millisecondsSinceEpoch}',
          'profileImage': null,
        }
      };
    }

    // Kiểm tra email không tồn tại
    if (!email.contains('@')) {
      return {
        'success': false,
        'message': 'Email không hợp lệ',
      };
    }

    // Mật khẩu không đúng
    return {
      'success': false,
      'message': 'Email hoặc mật khẩu không đúng',
    };
  }

  /// Mock register - tạo tài khoản giả
  static Future<Map<String, dynamic>> _mockRegister(
    String name,
    String email,
    String password,
  ) async {
    await Future.delayed(mockDelay);

    // Kiểm tra email đã tồn tại
    if (email == 'admin@gmail.com' || email == 'user@example.com') {
      return {
        'success': false,
        'message': 'Email đã được đăng ký',
      };
    }

    // Kiểm tra độ dài mật khẩu
    if (password.length < 6) {
      return {
        'success': false,
        'message': 'Mật khẩu phải ít nhất 6 ký tự',
      };
    }

    // Đăng ký thành công
    return {
      'success': true,
      'message': 'Đăng ký thành công',
      'data': {
        'id': 3,
        'name': name,
        'email': email,
        'phone': '',
        'address': '',
        'token': 'fake_token_new_${DateTime.now().millisecondsSinceEpoch}',
        'profileImage': null,
      }
    };
  }

  /// Mock get user profile
  static Future<Map<String, dynamic>> _mockGetUserProfile() async {
    await Future.delayed(mockDelay);

    return {
      'success': true,
      'message': 'Lấy profile thành công',
      'data': {
        'id': 1,
        'name': 'Admin User',
        'email': 'admin@gmail.com',
        'phone': '0912345678',
        'address': 'Hà Nội',
        'bio': 'Lập trình viên Flutter',
        'profileImage': null,
        'createdAt': '2024-01-01T00:00:00',
        'updatedAt': '2024-04-10T10:00:00',
      }
    };
  }

  /// Mock update profile
  static Future<Map<String, dynamic>> _mockUpdateProfile(
    String? name,
    String? email,
    String? phone,
    String? address,
    String? bio,
    String? resumeUrl,
  ) async {
    await Future.delayed(mockDelay);

    final currentUser = await getSavedUser();

    return {
      'success': true,
      'message': 'Cập nhật profile thành công',
      'data': {
        'id': currentUser?['id'] ?? 1,
        'name': name ?? currentUser?['name'] ?? 'Admin User',
        'email': email ?? currentUser?['email'] ?? 'admin@gmail.com',
        'phone': phone ?? currentUser?['phone'] ?? '',
        'address': address ?? currentUser?['address'] ?? '',
        'bio': bio ?? currentUser?['bio'] ?? '',
        'resumeUrl': resumeUrl ?? currentUser?['resumeUrl'] ?? '',
        'updatedAt': DateTime.now().toIso8601String(),
      }
    };
  }

  /// Mock logout
  static Future<Map<String, dynamic>> _mockLogout() async {
    await Future.delayed(mockDelay);

    return {
      'success': true,
      'message': 'Đã đăng xuất',
    };
  }

  /// Mock quên mật khẩu
  static Future<Map<String, dynamic>> _mockForgotPassword(String email) async {
    await Future.delayed(mockDelay);

    if (!email.contains('@') || !email.contains('.')) {
      return {
        'success': false,
        'message': 'Email không hợp lệ',
      };
    }

    if (email != 'admin@gmail.com' && email != 'user@example.com') {
      return {
        'success': false,
        'message': 'Email chưa được đăng ký',
      };
    }

    return {
      'success': true,
      'message': 'Liên kết khôi phục mật khẩu đã được gửi đến email của bạn',
      'data': {
        'email': email,
      }
    };
  }

  // ===== HELPER METHODS =====

  /// Parse response từ API thật
  static Map<String, dynamic> _parseResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi parse response: ${e.toString()}',
      };
    }
  }
}
