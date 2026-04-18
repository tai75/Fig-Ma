import 'package:flutter/material.dart';

class ExpiredJobsScreen extends StatelessWidget {
  const ExpiredJobsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Công việc hết hạn'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 8,
        itemBuilder: (context, index) => _buildExpiredJobCard(),
      ),
    );
  }

  Widget _buildExpiredJobCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[50],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.red[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.lock, color: Colors.red),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Expired Job Position', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const Text('Company Name', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                const Text('Hết hạn vào 2025-02-28', style: TextStyle(fontSize: 10, color: Colors.red)),
              ],
            ),
          ),
          const Icon(Icons.archive, color: Colors.red),
        ],
      ),
    );
  }
}
