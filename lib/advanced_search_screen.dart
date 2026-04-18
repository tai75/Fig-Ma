import 'package:flutter/material.dart';

import 'app_routes.dart';

class AdvancedSearchScreen extends StatefulWidget {
  const AdvancedSearchScreen({Key? key}) : super(key: key);

  @override
  State<AdvancedSearchScreen> createState() => _AdvancedSearchScreenState();
}

class _AdvancedSearchScreenState extends State<AdvancedSearchScreen> {
  final TextEditingController _keywordController = TextEditingController();
  String? selectedLocation;
  String? selectedSalary;
  String? selectedExperience;

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm nâng cao'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Từ khóa', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _keywordController,
              decoration: InputDecoration(
                hintText: 'Ví dụ: Flutter Developer',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Địa điểm', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButton<String>(
              isExpanded: true,
              value: selectedLocation,
              hint: const Text('Chọn địa điểm'),
              items: ['Hà Nội', 'TP.HCM', 'Đà Nẵng', 'Toàn quốc']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => selectedLocation = val),
            ),
            const SizedBox(height: 20),
            const Text('Mức lương', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButton<String>(
              isExpanded: true,
              value: selectedSalary,
              hint: const Text('Chọn mức lương'),
              items: ['0-10 triệu', '10-20 triệu', '20-30 triệu', '30+ triệu']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => selectedSalary = val),
            ),
            const SizedBox(height: 20),
            const Text('Kinh nghiệm', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButton<String>(
              isExpanded: true,
              value: selectedExperience,
              hint: const Text('Chọn kinh nghiệm'),
              items: ['Không yêu cầu', '0-1 năm', '1-3 năm', '3-5 năm', '5+ năm']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => selectedExperience = val),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final salaryRange = _salaryRangeFromLabel(selectedSalary);
                Navigator.pushNamed(
                  context,
                  AppRoutes.searchResults,
                  arguments: <String, dynamic>{
                    'query': _keywordController.text.trim(),
                    'location': _normalizeLocation(selectedLocation),
                    'salary': selectedSalary,
                    'category': null,
                    'experience': selectedExperience,
                    'minSalary': salaryRange?.$1,
                    'maxSalary': salaryRange?.$2,
                  },
                );
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Tìm kiếm'),
            ),
          ],
        ),
      ),
    );
  }

  String? _normalizeLocation(String? value) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return null;

    final normalized = raw.toLowerCase();
    if (normalized == 'tp.hcm' || normalized == 'tp hcm' || normalized == 'hcm') {
      return 'Hồ Chí Minh';
    }

    return raw;
  }

  (double, double?)? _salaryRangeFromLabel(String? label) {
    final normalized = (label ?? '').trim().toLowerCase();
    if (normalized.isEmpty) return null;

    if (normalized.startsWith('0-10')) return (0, 10);
    if (normalized.startsWith('10-20')) return (10, 20);
    if (normalized.startsWith('20-30')) return (20, 30);
    if (normalized.startsWith('30+')) return (30, null);
    return null;
  }
}
