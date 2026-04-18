import 'package:flutter/material.dart';

class CertificationsScreen extends StatelessWidget {
  const CertificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chứng chỉ'),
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
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Thêm chứng chỉ'),
            ),
            const SizedBox(height: 20),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) => _buildCertCard(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCertCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Certification Name', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Issuing Organization', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              IconButton(icon: const Icon(Icons.delete), onPressed: () {}),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Issued: Jan 2023', style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}
