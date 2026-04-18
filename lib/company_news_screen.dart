import 'package:flutter/material.dart';

class CompanyNewsScreen extends StatelessWidget {
  final String companyName;

  const CompanyNewsScreen({Key? key, this.companyName = 'Tech Corp'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tin tức từ $companyName'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 10,
        itemBuilder: (context, index) => _buildNewsCard(),
      ),
    );
  }

  Widget _buildNewsCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: const Icon(Icons.image, size: 80),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('News Title', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('News summary...', style: TextStyle(fontSize: 12, color: Colors.grey), maxLines: 2),
                SizedBox(height: 8),
                Text('3 ngày trước', style: TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
