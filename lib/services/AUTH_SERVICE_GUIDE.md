# AuthService - Hướng Dẫn Sử Dụng

## 📋 Giới Thiệu

`AuthService` là một service class quản lý xác thực và các API call. Nó hỗ trợ **chế độ mock data** (phát triển) và **gọi API thật** (production).

---

## ⚙️ Cấu Hình

### 1. Chuyển đổi Mock / Real API

**Bật mock data (mặc định):**
```dart
AuthService.useMockData = true;  // Sử dụng dữ liệu giả
```

**Tắt mock data để gọi API thật:**
```dart
AuthService.useMockData = false;  // Gọi API backend
AuthService.baseUrl = 'https://api.your-domain.com';  // Đặt URL backend
```

### 2. Điều Chỉnh Delay Giả Lập

```dart
// Mặc định: 1 giây
AuthService.mockDelay = const Duration(seconds: 2);  // Thay đổi thành 2 giây
```

---

## 🔑 Tài Khoản Test (Mock Data)

Khi sử dụng mock data, bạn có thể đăng nhập bằng:

| Email | Mật khẩu | Tên người dùng |
|-------|----------|-------------|
| `admin@gmail.com` | `123456` | Admin User |
| `user@example.com` | `123456` | Test User |

**Lưu ý:** Bất kỳ email/mật khẩu nào khác sẽ trả về lỗi "Email hoặc mật khẩu không đúng"

---

## 📱 Cách Sử Dụng

### Đăng Nhập (Login)

```dart
import 'services/auth_service.dart';

// Gọi API login
final response = await AuthService.login(
  email: 'admin@gmail.com',
  password: '123456',
);

if (response['success'] == true) {
  // Login thành công
  final user = response['data'];
  print('User ID: ${user['id']}');
  print('Token: ${user['token']}');
  print('Name: ${user['name']}');
  
  // Điều hướng tới home
  Navigator.of(context).pushAndRemoveUntil(...);
} else {
  // Login thất bại
  print('Error: ${response['message']}');
}
```

### Đăng Ký (Register)

```dart
final response = await AuthService.register(
  name: 'John Doe',
  email: 'john@example.com',
  password: 'password123',
);

if (response['success'] == true) {
  print('Đăng ký thành công');
  final newUser = response['data'];
  print('Token: ${newUser['token']}');
}
```

### Lấy Profile (Get User Profile)

```dart
final response = await AuthService.getUserProfile(
  token: 'your_token_here',
);

if (response['success'] == true) {
  final profile = response['data'];
  print('Name: ${profile['name']}');
  print('Email: ${profile['email']}');
}
```

### Cập Nhật Profile (Update Profile)

```dart
final response = await AuthService.updateProfile(
  token: 'your_token_here',
  name: 'New Name',
  email: 'new@example.com',
  phone: '0912345678',
  address: 'Hà Nội',
);

if (response['success'] == true) {
  print('Cập nhật thành công');
}
```

### Đăng Xuất (Logout)

```dart
final response = await AuthService.logout(
  token: 'your_token_here',
);

if (response['success'] == true) {
  // Xóa token khỏi storage
  // Điều hướng tới login
  Navigator.of(context).pushAndRemoveUntil(...);
}
```

---

## 📊 Response Format

### Success Response

```json
{
  "success": true,
  "message": "Đăng nhập thành công",
  "data": {
    "id": 1,
    "name": "Admin User",
    "email": "admin@gmail.com",
    "phone": "0912345678",
    "address": "Hà Nội",
    "token": "fake_token_admin_1712751234567",
    "profileImage": null
  }
}
```

### Error Response

```json
{
  "success": false,
  "message": "Email hoặc mật khẩu không đúng"
}
```

---

## 🛠️ Mở Rộng Service

### Thêm Endpoint Mới

**Bước 1:** Thêm method gọi API
```dart
static Future<Map<String, dynamic>> getJobs({required String token}) async {
  if (useMockData) {
    return _mockGetJobs();
  }
  
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/jobs'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 30));
    
    return _parseResponse(response);
  } catch (e) {
    return {
      'success': false,
      'message': 'Lỗi kết nối: ${e.toString()}',
    };
  }
}
```

**Bước 2:** Thêm mock mock data
```dart
static Future<Map<String, dynamic>> _mockGetJobs() async {
  await Future.delayed(mockDelay);
  
  return {
    'success': true,
    'message': 'Lấy danh sách việc thành công',
    'data': [
      {
        'id': 1,
        'title': 'Flutter Developer',
        'company': 'Tech Company',
        // ... more fields
      },
      // ... more jobs
    ]
  };
}
```

**Bước 3:** Sử dụng trong Screen
```dart
final response = await AuthService.getJobs(token: userToken);
```

---

## 💾 Lưu Trữ Token (Future Enhancement)

Để lưu token sau khi login, thêm package `flutter_secure_storage`:

```yaml
dependencies:
  flutter_secure_storage: ^9.0.0
```

Cập nhật `auth_service.dart`:
```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';
  
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }
  
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }
  
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }
}
```

---

## 🔄 Chuyển từ Mock sang API Thật

**Chỉ cần 2 bước:**

1. Đặt `useMockData = false`:
```dart
void main() {
  AuthService.useMockData = false;
  AuthService.baseUrl = 'https://api.your-domain.com';
  runApp(const MyApp());
}
```

2. Xác nhận các endpoint URL khớp với backend:
```dart
// Endpoints trong code
$baseUrl/auth/login
$baseUrl/auth/register
$baseUrl/user/profile
$baseUrl/auth/logout
```

**Không cần thay đổi UI hay logic gọi service!**

---

## ✅ Danh Sách Endpoints Hỗ Trợ

| Method | Endpoint | Hỗ Trợ Mock | Hỗ Trợ Real |
|--------|----------|-----------|-----------|
| `login()` | `/auth/login` | ✅ | ✅ |
| `register()` | `/auth/register` | ✅ | ✅ |
| `getUserProfile()` | `/user/profile` | ✅ | ✅ |
| `updateProfile()` | `/user/profile` | ✅ | ✅ |
| `logout()` | `/auth/logout` | ✅ | ✅ |

---

## 🐛 Debug Tips

### Xem request/response

Thêm log trong `_parseResponse()`:
```dart
static Map<String, dynamic> _parseResponse(http.Response response) {
  print('Status: ${response.statusCode}');
  print('Body: ${response.body}');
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
```

### Test endpoint trước khi release

```dart
// Thêm vào main() tạm thời
Future<void> _testApi() async {
  AuthService.useMockData = false; // Test API thật
  final response = await AuthService.login(
    email: 'admin@gmail.com',
    password: '123456',
  );
  print('Test Response: $response');
}
```

---

## 📌 Lời Khuyên Best Practice

1. **Lưu token** sau khi login bằng `flutter_secure_storage`
2. **Refresh token** tự động khi hết hạn
3. **Handle timeout** - thiết lập timeout phù hợp
4. **Logging & Analytics** - lưu log tất cả API calls
5. **Error Handling** - hiển thị error message hợp lý cho user
6. **Testing** - test cả mock data và API thật

---

## 📞 Hỗ Trợ

Nếu gặp vấn đề:
1. Kiểm tra URL endpoint có đúng không
2. Xác nhận token còn hạn không
3. Kiểm tra network connection
4. Xem logs trong debug console

---

**Tạo ngày:** 2024-04-10  
**Phiên bản:** 1.0  
**Author:** Development Team
