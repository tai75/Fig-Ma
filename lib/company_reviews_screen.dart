import 'package:flutter/material.dart';

class CompanyReviewsScreen extends StatelessWidget {
  final String companyName;

  const CompanyReviewsScreen({Key? key, this.companyName = 'Tech Corp'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Đánh giá $companyName'),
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
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const Text('4.5/5', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < 5; i++)
                        Icon(i < 4 ? Icons.star : Icons.star_border, color: Colors.amber, size: 20),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Dựa trên 128 đánh giá', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Viết đánh giá'),
            ),
            const SizedBox(height: 20),
            const Text('Đánh giá gần đây', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              itemBuilder: (context, index) => _buildReviewCard(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard() {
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
              const Text('Nguyễn Văn A', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  for (int i = 0; i < 5; i++)
                    Icon(i < 4 ? Icons.star : Icons.star_border, color: Colors.amber, size: 16),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Công ty có không khí làm việc tốt, quản lý chuyên nghiệp.', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          const Text('2 tuần trước', style: TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}
