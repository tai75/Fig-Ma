import 'package:flutter/material.dart';

import 'services/feature_service.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({Key? key}) : super(key: key);

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  String _selectedCategory = 'general';
  bool _isSubmitting = false;
  late Future<List<SupportTicketData>> _ticketsFuture;

  static const List<_FaqItem> _faqItems = [
    _FaqItem('Làm cách nào để tạo hồ sơ?', 'Bấm vào "Cá nhân" > "Hồ sơ cá nhân" để bắt đầu'),
    _FaqItem('Tôi có thể ứng tuyển bao nhiêu công việc?', 'Người dùng miễn phí có thể ứng tuyển tối đa 5 công việc/ngày'),
    _FaqItem('Làm cách nào để liên hệ với công ty?', 'Bấm vào công việc > Liên hệ công ty'),
    _FaqItem('Làm sao để lưu tìm kiếm?', 'Mở tìm kiếm nâng cao và chọn "Lưu tìm kiếm" sau khi lọc xong'),
  ];

  @override
  void initState() {
    super.initState();
    _ticketsFuture = FeatureService.fetchSupportTickets();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (_isSubmitting) return;

    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();
    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tiêu đề và nội dung')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await FeatureService.submitSupportTicket(
        category: _selectedCategory,
        subject: subject,
        message: message,
      );

      _subjectController.clear();
      _messageController.clear();
      setState(() {
        _ticketsFuture = FeatureService.fetchSupportTickets();
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã gửi yêu cầu hỗ trợ')),
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trung tâm trợ giúp'),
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
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm câu hỏi...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Câu hỏi thường gặp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            ..._filteredFaqItems
                .map((item) => _buildFAQItem(item.question, item.answer))
                .toList(),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Không tìm thấy câu trả lời?', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    items: const [
                      DropdownMenuItem(value: 'general', child: Text('Hỗ trợ chung')),
                      DropdownMenuItem(value: 'job', child: Text('Ứng tuyển công việc')),
                      DropdownMenuItem(value: 'account', child: Text('Tài khoản')),
                      DropdownMenuItem(value: 'payment', child: Text('Thanh toán')),
                    ],
                    onChanged: (value) => setState(() => _selectedCategory = value ?? 'general'),
                    decoration: const InputDecoration(labelText: 'Danh mục hỗ trợ'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _subjectController,
                    decoration: const InputDecoration(labelText: 'Tiêu đề'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _messageController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(labelText: 'Nội dung'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitTicket,
                    child: Text(_isSubmitting ? 'Đang gửi...' : 'Liên hệ với chúng tôi'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<SupportTicketData>>(
              future: _ticketsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ));
                }

                final tickets = snapshot.data ?? <SupportTicketData>[];
                if (tickets.isEmpty) {
                  return const Text('Chưa có yêu cầu hỗ trợ nào.');
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Yêu cầu gần đây', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...tickets.take(3).map(
                      (ticket) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[200]!),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ticket.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('${ticket.category} • ${ticket.status}'),
                            const SizedBox(height: 4),
                            Text(ticket.message, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<_FaqItem> get _filteredFaqItems {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _faqItems;
    return _faqItems.where((item) {
      return item.question.toLowerCase().contains(query) || item.answer.toLowerCase().contains(query);
    }).toList();
  }

  Widget _buildFAQItem(String question, String answer) {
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
          Text(question, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(answer, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _FaqItem {
  const _FaqItem(this.question, this.answer);

  final String question;
  final String answer;
}
