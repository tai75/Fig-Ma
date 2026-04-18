import 'package:flutter/material.dart';

class JobRequirementsChecklistScreen extends StatefulWidget {
  const JobRequirementsChecklistScreen({Key? key}) : super(key: key);

  @override
  State<JobRequirementsChecklistScreen> createState() => _JobRequirementsChecklistScreenState();
}

class _JobRequirementsChecklistScreenState extends State<JobRequirementsChecklistScreen> {
  final List<bool> _checkedItems = [true, false, true, false];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách yêu cầu'),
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
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tiến trình:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: 0.5,
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('50% hoàn thành', style: TextStyle(fontSize: 12, color: Colors.blue)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Yêu cầu:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildRequirementItem('CV/Sơ yếu lý lịch', 0),
            _buildRequirementItem('Thư giới thiệu', 1),
            _buildRequirementItem('Portfolio', 2),
            _buildRequirementItem('Giấy chứng chỉ', 3),
          ],
        ),
      ),
    );
  }

  Widget _buildRequirementItem(String title, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
        color: _checkedItems[index] ? Colors.green[50] : null,
      ),
      child: Row(
        children: [
          Checkbox(
            value: _checkedItems[index],
            onChanged: (val) => setState(() => _checkedItems[index] = val ?? false),
          ),
          Expanded(child: Text(title)),
          Icon(_checkedItems[index] ? Icons.check_circle : Icons.circle_outlined, color: Colors.grey),
        ],
      ),
    );
  }
}
