import 'package:flutter/material.dart';

class CompanyAboutScreen extends StatelessWidget {
  final String companyName;

  const CompanyAboutScreen({Key? key, this.companyName = 'Tech Corp'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Về $companyName'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Giới thiệu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            const Text(
              'Công ty công nghệ hàng đầu Việt Nam với 10+ năm kinh nghiệm trong phát triển phần mềm. Chúng tôi chuyên cung cấp các giải pháp công nghệ tiên tiến cho các doanh nghiệp.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            const Text('Thông tin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildInfoRow('Thành lập', '2013'),
            _buildInfoRow('Quy mô', '500+ nhân viên'),
            _buildInfoRow('Tính chất', 'Công ty TNHH'),
            _buildInfoRow('Lĩnh vực', 'Công nghệ Phần mềm'),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            const Text('Văn hóa công ty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildTag('Innovative'),
            _buildTag('Collaborative'),
            _buildTag('Professional'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      margin: const EdgeInsets.only(right: 8, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.blue)),
    );
  }
}
