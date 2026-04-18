import 'package:flutter/material.dart';

class FilterJobsScreen extends StatefulWidget {
  const FilterJobsScreen({Key? key}) : super(key: key);

  @override
  State<FilterJobsScreen> createState() => _FilterJobsScreenState();
}

class _FilterJobsScreenState extends State<FilterJobsScreen> {
  String? selectedLocation;
  String? selectedSalary;
  List<String> selectedCategories = [];
  bool isRemote = false;
  bool isFullTime = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lọc công việc'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Địa điểm', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: selectedLocation,
                    hint: const Text('Chọn I địa điểm'),
                    items: ['Hà Nội', 'TP.HCM', 'Đà Nẵng', 'Toàn quốc']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setState(() => selectedLocation = val),
                  ),
                  const SizedBox(height: 24),
                  const Text('Mức lương', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: selectedSalary,
                    hint: const Text('Chọn mức lương'),
                    items: ['0-10 triệu', '10-20 triệu', '20-30 triệu', '30+ triệu']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setState(() => selectedSalary = val),
                  ),
                  const SizedBox(height: 24),
                  const Text('Loại công việc', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    title: const Text('Full-time'),
                    value: isFullTime,
                    onChanged: (val) => setState(() => isFullTime = val ?? false),
                  ),
                  CheckboxListTile(
                    title: const Text('Làm việc từ nhà'),
                    value: isRemote,
                    onChanged: (val) => setState(() => isRemote = val ?? false),
                  ),
                  const SizedBox(height: 24),
                  const Text('Lĩnh vực', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: ['IT', 'Marketing', 'Design', 'Sales', 'HR', 'Finance']
                        .map((e) => FilterChip(
                          label: Text(e),
                          selected: selectedCategories.contains(e),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                selectedCategories.add(e);
                              } else {
                                selectedCategories.remove(e);
                              }
                            });
                          },
                        ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    selectedLocation = null;
                    selectedSalary = null;
                    selectedCategories = [];
                    isRemote = false;
                    isFullTime = false;
                  });
                },
                child: const Text('Đặt lại'),
              ),
            ),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Áp dụng'),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
