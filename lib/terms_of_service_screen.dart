import 'package:flutter/material.dart';

import 'app_theme.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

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
          'Điều khoản dịch vụ',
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

1. Chấp thuận điều khoản
Khi sử dụng ứng dụng, bạn xác nhận đã đọc, hiểu và đồng ý tuân thủ các Điều khoản dịch vụ này. Nếu không đồng ý, vui lòng ngừng sử dụng ứng dụng.

2. Tài khoản và hồ sơ
Bạn chịu trách nhiệm đối với thông tin đã cung cấp trong hồ sơ, bao gồm dữ liệu cá nhân, học vấn, kinh nghiệm và tài liệu đính kèm. Vui lòng đảm bảo thông tin chính xác, đầy đủ và được cập nhật.

3. Sử dụng tính năng ứng tuyển
Ứng dụng hỗ trợ tìm kiếm việc làm, gửi đơn ứng tuyển và trao đổi với nhà tuyển dụng. Bạn cam kết không sử dụng nền tảng cho hành vi gian lận, quấy rối, phát tán nội dung rác hoặc mục đích trái pháp luật.

4. Tài liệu tải lên
Bạn vẫn là chủ sở hữu các tệp đã tải lên (CV, hồ sơ năng lực, tài liệu liên quan). Khi tải tệp, bạn cho phép hệ thống xử lý và hiển thị dữ liệu đó để phục vụ chức năng cốt lõi của ứng dụng.

5. Hành vi bị nghiêm cấm
Bạn không được:
- Mạo danh cá nhân hoặc tổ chức khác.
- Tải lên mã độc, tệp gây hại hoặc nội dung vi phạm pháp luật.
- Can thiệp trái phép vào bảo mật, hạ tầng hoặc tính ổn định của dịch vụ.

6. Tính sẵn sàng của dịch vụ
Chúng tôi có thể cập nhật, tạm dừng hoặc thay đổi một phần tính năng nhằm nâng cao chất lượng, đảm bảo an toàn hệ thống hoặc tuân thủ yêu cầu pháp lý.

7. Giới hạn trách nhiệm
Dịch vụ được cung cấp theo hiện trạng. Chúng tôi không chịu trách nhiệm cho các thiệt hại gián tiếp hoặc kết quả tuyển dụng phát sinh từ quyết định của bên thứ ba.

8. Sửa đổi điều khoản
Điều khoản có thể được điều chỉnh theo từng thời điểm. Việc tiếp tục sử dụng ứng dụng sau khi cập nhật đồng nghĩa với việc bạn chấp nhận phiên bản điều khoản mới.

9. Liên hệ hỗ trợ
Nếu có thắc mắc về điều khoản, vui lòng liên hệ đội ngũ hỗ trợ qua kênh trợ giúp trong ứng dụng.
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