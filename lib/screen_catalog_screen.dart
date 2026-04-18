import 'package:flutter/material.dart';

import 'app_routes.dart';

class ScreenCatalogScreen extends StatelessWidget {
  const ScreenCatalogScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = <_CatalogItem>[
      _CatalogItem('Trang chủ', AppRoutes.mainWrapper),
      _CatalogItem('Tin nhắn', AppRoutes.notifications),
      _CatalogItem('Danh sách công việc hot', AppRoutes.trendingJobs),
      _CatalogItem('Công việc đề xuất', AppRoutes.recommendedJobs),
      _CatalogItem('So sánh công việc', AppRoutes.jobComparison),
      _CatalogItem('Tìm kiếm nâng cao', AppRoutes.advancedSearch),
      _CatalogItem('Tìm kiếm toàn cục', AppRoutes.globalSearch),
      _CatalogItem('Lọc công việc', AppRoutes.filterJobs),
      _CatalogItem('Hồ sơ công ty', AppRoutes.companyProfile),
      _CatalogItem('Chi tiết ứng tuyển', AppRoutes.appliedJobDetails),
      _CatalogItem('Trạng thái ứng tuyển', AppRoutes.applicationStatus),
      _CatalogItem('Cài đặt', AppRoutes.settings),
      _CatalogItem('Xác thực 2 yếu tố', AppRoutes.twoFactorAuth),
      _CatalogItem('CV Templates', AppRoutes.cvTemplates),
      _CatalogItem('Premium', AppRoutes.premium),
      _CatalogItem('Help Center', AppRoutes.helpCenter),
      _CatalogItem('Feedback', AppRoutes.feedback),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen Catalog'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tileColor: Colors.grey.shade100,
            title: Text(item.title),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.pushNamed(context, item.route),
          );
        },
      ),
    );
  }
}

class _CatalogItem {
  const _CatalogItem(this.title, this.route);

  final String title;
  final String route;
}
