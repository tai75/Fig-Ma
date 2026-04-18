import 'package:flutter/material.dart';

class JobPreferencesScreen extends StatefulWidget {
  const JobPreferencesScreen({Key? key}) : super(key: key);

  @override
  State<JobPreferencesScreen> createState() => _JobPreferencesScreenState();
}

class _JobPreferencesScreenState extends State<JobPreferencesScreen> {
  String? preferredLocation;
  String? minSalary;
  List<String> jobTypes = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sở thích công việc'),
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
            const Text('Vị trí mong muốn', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButton<String>(
              isExpanded: true,
              value: preferredLocation,
              hint: const Text('Chọn vị trí'),
              items: ['Hà Nội', 'TP.HCM', 'Đà Nẵng', 'Toàn quốc']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => preferredLocation = val),
            ),
            const SizedBox(height: 20),
            const Text('Mức lương tối thiểu', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButton<String>(
              isExpanded: true,
              value: minSalary,
              hint: const Text('Chọn mức lương'),
              items: ['10 triệu', '15 triệu', '20 triệu', '30 triệu', '50+ triệu']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => minSalary = val),
            ),
            const SizedBox(height: 20),
            const Text('Loại công việc', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            CheckboxListTile(
              title: const Text('Full-time'),
              value: jobTypes.contains('Full-time'),
              onChanged: (val) {
                setState(() {
                  if (val!) jobTypes.add('Full-time');
                  else jobTypes.remove('Full-time');
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Part-time'),
              value: jobTypes.contains('Part-time'),
              onChanged: (val) {
                setState(() {
                  if (val!) jobTypes.add('Part-time');
                  else jobTypes.remove('Part-time');
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Freelance'),
              value: jobTypes.contains('Freelance'),
              onChanged: (val) {
                setState(() {
                  if (val!) jobTypes.add('Freelance');
                  else jobTypes.remove('Freelance');
                });
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Lưu sở thích'),
            ),
          ],
        ),
      ),
    );
  }
}
