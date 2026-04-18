class JobData {
  const JobData({
    required this.id,
    required this.companyId,
    required this.companyLogo,
    required this.title,
    required this.company,
    required this.location,
    required this.salary,
    required this.category,
    this.isSaved = false,
    this.isApplied = false,
  });

  factory JobData.fromJson(Map<String, dynamic> json) {
    return JobData(
      id: _toInt(json['id']),
      companyId: _toInt(json['companyId']),
      companyLogo: (json['companyLogo'] ?? '🏢').toString(),
      title: (json['title'] ?? '').toString(),
      company: (json['company'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      salary: (json['salary'] ?? '').toString(),
      category: (json['category'] ?? 'Khác').toString(),
      isSaved: _toBool(json['isSaved']),
      isApplied: _toBool(json['isApplied']),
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

  JobData copyWith({
    bool? isSaved,
    bool? isApplied,
  }) {
    return JobData(
      id: id,
      companyId: companyId,
      companyLogo: companyLogo,
      title: title,
      company: company,
      location: location,
      salary: salary,
      category: category,
      isSaved: isSaved ?? this.isSaved,
      isApplied: isApplied ?? this.isApplied,
    );
  }

  final int id;
  final int companyId;
  final String companyLogo;
  final String title;
  final String company;
  final String location;
  final String salary;
  final String category;
  final bool isSaved;
  final bool isApplied;
}
