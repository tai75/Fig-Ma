import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'app_routes.dart';
import 'custom_widgets.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final Set<String> _selectedCategories = <String>{'Full-time', 'Remote'};
  RangeValues _salaryRange = const RangeValues(8, 25);

  static const List<String> _categories = <String>[
    'Full-time',
    'Part-time',
    'Remote',
    'Hybrid',
    'Contract',
    'Internship',
  ];

  String _formatSalary(double value) {
    return '${value.toStringAsFixed(0)} triệu';
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  String? _selectedEmploymentTypesQuery() {
    const mapping = <String, String>{
      'Full-time': 'full_time',
      'Part-time': 'part_time',
      'Contract': 'contract',
      'Internship': 'internship',
      'Remote': 'remote',
      'Hybrid': 'hybrid',
    };

    final values = _selectedCategories
        .map((category) => mapping[category])
        .whereType<String>()
        .toList();

    if (values.isEmpty) return null;
    return values.join(',');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.veryLightGray,
      appBar: AppBar(
        backgroundColor: AppTheme.veryLightGray,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        titleSpacing: 0,
        title: const Text(
          'Bộ lọc',
          style: TextStyle(
            fontFamily: 'sans-serif',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Loại công việc',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _categories.map((category) {
                          final bool selected = _selectedCategories.contains(category);
                          return ChoiceChip(
                            label: Text(
                              category,
                              style: TextStyle(
                                fontFamily: 'sans-serif',
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : Colors.black87,
                              ),
                            ),
                            selected: selected,
                            selectedColor: AppTheme.primaryBlue,
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                              side: BorderSide(
                                color: selected ? AppTheme.primaryBlue : const Color(0xFFD8DDE3),
                              ),
                            ),
                            onSelected: (_) => _toggleCategory(category),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Mức lương mong muốn',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatSalary(_salaryRange.start),
                            style: const TextStyle(
                              fontFamily: 'sans-serif',
                              color: Color(0xFF7E8793),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _formatSalary(_salaryRange.end),
                            style: const TextStyle(
                              fontFamily: 'sans-serif',
                              color: Color(0xFF7E8793),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      RangeSlider(
                        values: _salaryRange,
                        min: 0,
                        max: 50,
                        divisions: 50,
                        activeColor: AppTheme.primaryBlue,
                        inactiveColor: const Color(0xFFD8DDE3),
                        onChanged: (values) {
                          setState(() {
                            _salaryRange = values;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFD8DDE3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Color(0xFF7E8793)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Lương mong muốn: ${_formatSalary(_salaryRange.start)} - ${_formatSalary(_salaryRange.end)}',
                                style: const TextStyle(
                                  fontFamily: 'sans-serif',
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: PrimaryButton(
                text: 'Áp dụng bộ lọc',
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.searchResults,
                    arguments: <String, dynamic>{
                      'query': '',
                      'employmentTypes': _selectedEmploymentTypesQuery(),
                      'minSalary': _salaryRange.start,
                      'maxSalary': _salaryRange.end,
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}