import 'package:flutter/material.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phương thức thanh toán'),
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
            const Text('Thẻ tín dụng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            _buildPaymentCard('💳 Visa', '**** **** **** 1234', 'Mặc định'),
            _buildPaymentCard('💳 Mastercard', '**** **** **** 5678', ''),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Thêm phương thức thanh toán'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard(String cardType, String cardNumber, String label) {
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
              Text(cardType, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(cardNumber, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if (label.isNotEmpty)
                Text(label, style: const TextStyle(fontSize: 10, color: Colors.blue)),
            ],
          ),
          IconButton(icon: const Icon(Icons.delete), onPressed: () {}),
        ],
      ),
    );
  }
}
