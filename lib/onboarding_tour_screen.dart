import 'package:flutter/material.dart';

class OnboardingTourScreen extends StatefulWidget {
  const OnboardingTourScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingTourScreen> createState() => _OnboardingTourScreenState();
}

class _OnboardingTourScreenState extends State<OnboardingTourScreen> {
  int _currentStep = 0;
  final List<Map<String, String>> steps = [
    {
      'title': 'Tìm kiếm công việc',
      'description': 'Duyệt qua hàng nghìn công việc từ các công ty hàng đầu',
      'icon': '🔍',
    },
    {
      'title': 'Ứng tuyển dễ dàng',
      'description': 'Ứng tuyển chỉ bằng một clic với CV của bạn',
      'icon': '📝',
    },
    {
      'title': 'Theo dõi ứng tuyển',
      'description': 'Quản lý tất cả các đơn ứng tuyển của bạn ở một nơi',
      'icon': '📊',
    },
    {
      'title': 'Nhận thông báo',
      'description': 'Được thông báo khi có cơ hội mới phù hợp với bạn',
      'icon': '🔔',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(steps[_currentStep]['icon']!, style: const TextStyle(fontSize: 80)),
                  const SizedBox(height: 20),
                  Text(
                    steps[_currentStep]['title']!,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    steps[_currentStep]['description']!,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _currentStep > 0 ? () => setState(() => _currentStep--) : null,
                  child: const Text('Trước'),
                ),
                Row(
                  children: [
                    for (int i = 0; i < steps.length; i++)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _currentStep ? Colors.blue : Colors.grey,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                ElevatedButton(
                  onPressed: _currentStep < steps.length - 1
                      ? () => setState(() => _currentStep++)
                      : () => Navigator.pop(context),
                  child: Text(_currentStep == steps.length - 1 ? 'Bắt đầu' : 'Tiếp'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
