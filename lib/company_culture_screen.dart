import 'package:flutter/material.dart';

class CompanyCultureScreen extends StatelessWidget {
  final String companyName;

  const CompanyCultureScreen({Key? key, this.companyName = 'Tech Corp'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Văn hóa $companyName'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: 12,
        itemBuilder: (context, index) => _buildCultureCard(),
      ),
    );
  }

  Widget _buildCultureCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.image, size: 80, color: Colors.white),
    );
  }
}
