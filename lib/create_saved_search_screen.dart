import 'package:flutter/material.dart';

import 'services/feature_service.dart';

class CreateSavedSearchScreen extends StatefulWidget {
  const CreateSavedSearchScreen({
    Key? key,
    this.initialKeyword,
    this.initialLocation,
    this.initialSalaryRange,
    this.initialCategory,
  }) : super(key: key);

  final String? initialKeyword;
  final String? initialLocation;
  final String? initialSalaryRange;
  final String? initialCategory;

  @override
  State<CreateSavedSearchScreen> createState() => _CreateSavedSearchScreenState();
}

class _CreateSavedSearchScreenState extends State<CreateSavedSearchScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _keywordController = TextEditingController();
  String? selectedLocation;
  String? selectedSalary;
  bool notifyMe = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _keywordController.text = widget.initialKeyword ?? '';
    selectedLocation = widget.initialLocation;
    selectedSalary = widget.initialSalaryRange;
    _nameController.text = _buildDefaultName();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _keywordController.dispose();
    super.dispose();
  }

  String _buildDefaultName() {
    final keyword = (widget.initialKeyword ?? '').trim();
    if (keyword.isNotEmpty) {
      return 'Tìm kiếm: $keyword';
    }
    return 'Tìm kiếm đã lưu';
  }

  Future<void> _saveSearch() async {
    if (_isSubmitting) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên cho tìm kiếm đã lưu')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await FeatureService.createSavedSearch(
        name: name,
        keyword: _keywordController.text.trim().isEmpty ? null : _keywordController.text.trim(),
        location: selectedLocation,
        category: widget.initialCategory,
        salaryRange: selectedSalary,
        notifyOnNewJob: notifyMe,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu tìm kiếm')),
      );
      Navigator.pop(context, true);
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo tìm kiếm lưu'),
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
            const Text('Tên tìm kiếm', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Ví dụ: Flutter Hà Nội 20-30 triệu',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),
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
              items: ['10-20 triệu', '20-30 triệu', '30-50 triệu', '50+ triệu']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => selectedSalary = val),
            ),
            const SizedBox(height: 20),
            CheckboxListTile(
              title: const Text('Thông báo khi có công việc mới'),
              value: notifyMe,
              onChanged: (val) => setState(() => notifyMe = val ?? false),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _saveSearch,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: Text(_isSubmitting ? 'Đang lưu...' : 'Lưu tìm kiếm'),
            ),
          ],
        ),
      ),
    );
  }
}
