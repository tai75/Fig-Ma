import 'package:flutter/material.dart';

class PrivacyAndDataScreen extends StatelessWidget {
  const PrivacyAndDataScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quyền riêng tư & Dữ liệu'),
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
            const Text('Chia sẻ dữ liệu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildToggleSetting('Chia sẻ hồ sơ với công ty'),
            _buildToggleSetting('Cho phép lưu tìm kiếm'),
            _buildToggleSetting('Nhận đề xuất công việc'),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            const Text('Dữ liệu của tôi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Tải xuống dữ liệu của tôi'),
              subtitle: const Text('Lấy bản sao tất cả dữ liệu cá nhân'),
              trailing: const Icon(Icons.arrow_forward, size: 20),
              onTap: () {},
            ),
            ListTile(
              title: const Text('Xóa dữ liệu'),
              subtitle: const Text('Xóa vĩnh viễn dữ liệu của tôi'),
              trailing: const Icon(Icons.arrow_forward, size: 20),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleSetting(String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Switch(value: false, onChanged: (val) {}),
        ],
      ),
    );
  }
}
