import 'package:flutter/material.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt tài khoản'),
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
            const Text('Thông tin cơ bản', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildSettingItem('Email', 'user@email.com'),
            _buildSettingItem('Số điện thoại', '+84 123 456 789'),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            const Text('Quyền riêng tư', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildToggleSetting('Hộ thoại từ HÃ sẽc công khai'),
            _buildToggleSetting('Cho phép tìm kiếm hồ sơ'),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            const Text('Tài khoản', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Thay đổi mật khẩu'),
              trailing: const Icon(Icons.arrow_forward, size: 20),
              onTap: () {},
            ),
            ListTile(
              title: const Text('Xóa tài khoản'),
              trailing: const Icon(Icons.arrow_forward, size: 20),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem(String label, String value) {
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const Icon(Icons.edit, size: 20, color: Colors.blue),
        ],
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
          Switch(value: true, onChanged: (val) {}),
        ],
      ),
    );
  }
}
