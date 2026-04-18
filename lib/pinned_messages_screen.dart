import 'package:flutter/material.dart';

class PinnedMessagesScreen extends StatelessWidget {
  final String conversationName;

  const PinnedMessagesScreen({Key? key, required this.conversationName}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tin nhắn đã ghim'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) => _buildPinnedMessage(),
      ),
    );
  }

  Widget _buildPinnedMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(8),
        color: Colors.blue[50],
      ),
      child: Row(
        children: [
          const Icon(Icons.push_pin, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Tin nhắn ghim', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('2 ngày trước', style: TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
