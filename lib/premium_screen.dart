import 'package:flutter/material.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nâng cấp Premium'),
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
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.blue[400]!, Colors.blue[800]!]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Premium Pro', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 8),
                  Text('99.000 VNĐ/tháng', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 16),
                  Text('Lợi ích:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('✓ Xem hồ sơ xem bạn\n✓ Ứng tuyển không giới hạn\n✓ Hỗ trợ ưu tiên\n✓ CV nổi bật', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Nâng cấp ngay'),
            ),
            const SizedBox(height: 20),
            const Text('Gói miễn phí', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildFeature('Ứng tuyển tối đa 5 công việc/ngày', false),
            _buildFeature('Xem giới hạn hồ sơ xem bạn', false),
            _buildFeature('Không hỗ trợ ưu tiên', false),
            const SizedBox(height: 20),
            const Text('Gói Premium', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildFeature('Ứng tuyển không giới hạn', true),
            _buildFeature('Xem tất cả hồ sơ xem bạn', true),
            _buildFeature('Hỗ trợ ưu tiên 24/7', true),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(String text, bool isPremium) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(isPremium ? Icons.check_circle : Icons.close, color: isPremium ? Colors.green : Colors.grey),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
