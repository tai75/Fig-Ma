import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

class ProfileSetupSummaryService {
  static const String _countryPrefix = 'setup_country_';
  static const String _personalPrefix = 'setup_personal_';
  static const String _educationPrefix = 'setup_education_';
  static const String _experiencePrefix = 'setup_experience_';
  static const String _workPrefix = 'setup_work_';
  static const String _projectPrefix = 'setup_project_';
  static const String _skillsPrefix = 'setup_skills_';

  static Future<void> saveCountry(String country) async {
    final userId = await _userId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_countryPrefix$userId', country);
  }

  static Future<void> savePersonalInfo(Map<String, dynamic> data) async {
    final userId = await _userId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_personalPrefix$userId', jsonEncode(data));
  }

  static Future<void> saveEducationList(List<Map<String, dynamic>> data) async {
    final userId = await _userId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_educationPrefix$userId', jsonEncode(data));
  }

  static Future<void> saveExperienceChoice(String choice) async {
    final userId = await _userId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_experiencePrefix$userId', choice);
  }

  static Future<void> saveWorkProfile(Map<String, dynamic> data) async {
    final userId = await _userId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_workPrefix$userId', jsonEncode(data));
  }

  static Future<void> saveProjectDetail(Map<String, dynamic> data) async {
    final userId = await _userId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_projectPrefix$userId', jsonEncode(data));
  }

  static Future<void> saveSkills(List<String> skills) async {
    final userId = await _userId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('$_skillsPrefix$userId', skills);
  }

  static Future<Map<String, dynamic>> getSummary() async {
    final userId = await _userId();
    if (userId == null) return <String, dynamic>{};

    final prefs = await SharedPreferences.getInstance();

    return <String, dynamic>{
      'country': prefs.getString('$_countryPrefix$userId') ?? '',
      'personal': _readJsonMap(prefs.getString('$_personalPrefix$userId')),
      'education': _readJsonList(prefs.getString('$_educationPrefix$userId')),
      'experience': prefs.getString('$_experiencePrefix$userId') ?? '',
      'work': _readJsonMap(prefs.getString('$_workPrefix$userId')),
      'project': _readJsonMap(prefs.getString('$_projectPrefix$userId')),
      'skills': prefs.getStringList('$_skillsPrefix$userId') ?? <String>[],
    };
  }

  static Future<String?> _userId() async {
    final user = await AuthService.getSavedUser();
    final id = user?['id']?.toString().trim();
    if (id == null || id.isEmpty) return null;
    return id;
  }

  static Map<String, dynamic> _readJsonMap(String? raw) {
    if (raw == null || raw.isEmpty) return <String, dynamic>{};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  static List<Map<String, dynamic>> _readJsonList(String? raw) {
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];
      return decoded
          .whereType<Map>()
          .map((item) => item.map((key, value) => MapEntry(key.toString(), value)))
          .toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }
}
