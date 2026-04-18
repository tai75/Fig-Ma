import 'package:flutter/material.dart';

import 'app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.veryLightGray,
      appBar: AppBar(
        backgroundColor: AppTheme.veryLightGray,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: const Text(
          'Chính sách bảo mật',
          style: TextStyle(
            fontFamily: 'sans-serif',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
      body: const SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: _PolicyText(
            text: '''
Cập nhật lần cuối: 10/04/2026

1. Dữ liệu chúng tôi thu thập
Chúng tôi thu thập thông tin bạn cung cấp trực tiếp, bao gồm họ tên, email, số điện thoại, thông tin học vấn, kinh nghiệm làm việc và các tài liệu bạn tải lên.

2. Mục đích sử dụng dữ liệu
Thông tin của bạn được sử dụng để:
- Tạo và duy trì hồ sơ ứng viên.
- Gợi ý công việc phù hợp với kỹ năng và kinh nghiệm.
- Hỗ trợ quy trình ứng tuyển và trao đổi với nhà tuyển dụng.
- Cải thiện chất lượng sản phẩm, độ ổn định và trải nghiệm người dùng.

3. Xử lý tài liệu tải lên
Các tệp như PDF, DOC, DOCX chỉ được xử lý trong phạm vi chức năng liên quan đến hồ sơ và quy trình ứng tuyển.

4. Thông báo và tùy chọn cá nhân
Bạn có thể bật/tắt thông báo đẩy và thông báo trong ứng dụng bất kỳ lúc nào tại màn hình cài đặt thông báo.

5. Chia sẻ dữ liệu
Chúng tôi không bán dữ liệu cá nhân của bạn. Dữ liệu chỉ được chia sẻ trong phạm vi cần thiết cho quy trình tuyển dụng hoặc vận hành dịch vụ theo thỏa thuận.

6. Bảo mật dữ liệu
Chúng tôi áp dụng các biện pháp kỹ thuật và tổ chức phù hợp nhằm ngăn chặn truy cập trái phép, lạm dụng hoặc rò rỉ dữ liệu cá nhân.

7. Thời gian lưu trữ
Dữ liệu được lưu trữ trong thời gian tài khoản còn hoạt động hoặc theo yêu cầu pháp lý và nhu cầu vận hành hợp lý.

8. Quyền của người dùng
Bạn có quyền yêu cầu truy cập, chỉnh sửa hoặc xóa dữ liệu cá nhân theo quy định pháp luật hiện hành và chính sách hỗ trợ của nền tảng.

9. Cập nhật chính sách
Chính sách này có thể được điều chỉnh theo từng giai đoạn. Các thay đổi quan trọng sẽ được phản ánh tại ngày cập nhật ở đầu văn bản.

10. Liên hệ
Nếu có câu hỏi về quyền riêng tư, vui lòng liên hệ chúng tôi qua kênh hỗ trợ trong ứng dụng.
''',
          ),
        ),
      ),
    );
  }
}

class _PolicyText extends StatelessWidget {
  const _PolicyText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'sans-serif',
        fontSize: 15,
        height: 1.6,
        color: Color(0xFF334155),
      ),
    );
  }
}