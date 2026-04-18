class AppConfig {
  // ===== API CONFIGURATION =====
  
  /// Sử dụng mock data hay API thật
  /// true = Mock data (phát triển/testing)
  /// false = API thật (production)
  static const bool useMockData = false;
  
  /// URL base của backend API
  static const String apiBaseUrl = 'http://localhost:3000';
  
  /// Timeout cho HTTP requests (giây)
  static const int requestTimeoutSeconds = 30;
  
  /// Delay giả lập cho mock API (tính bằng giây)
  /// Dùng để test loading UI
  static const int mockApiDelaySeconds = 1;
  
  // ===== APP CONFIGURATION =====
  
  /// Tên ứng dụng
  static const String appName = 'Job Seeker App';
  
  /// Phiên bản ứng dụng
  static const String appVersion = '1.0.0';
  
  /// Bật debug logging
  static const bool enableDebugLogging = true;
  
  // ===== FEATURE FLAGS =====
  
  /// Bật/tắt tính năng của ứng dụng
  static const bool enableNotifications = true;
  static const bool enableSocialLogin = false;
  static const bool enableProfileVerification = false;
  
  // ===== THEME CONFIGURATION =====
  
  /// Tên theme mặc định
  static const String defaultTheme = 'light';
  
  /// Ngôn ngữ mặc định
  static const String defaultLanguage = 'vi';
}
