import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({
    super.key,
    this.showBackButton = true,
  });

  final bool showBackButton;

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final List<_PdfFileItem> _files = [
    const _PdfFileItem(name: 'Hoang Bao - CV.pdf', sizeLabel: '867 KB'),
    const _PdfFileItem(name: 'Portfolio Designer.pdf', sizeLabel: '1.2 MB'),
  ];

  Future<void> _pickPdfFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      allowMultiple: false,
      withData: false,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    final file = result.files.single;
    setState(() {
      _files.insert(
        0,
        _PdfFileItem(
          name: file.name,
          sizeLabel: file.size > 0 ? _formatBytes(file.size) : 'Không xác định',
        ),
      );
    });
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    final double kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    final double mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.veryLightGray,
      appBar: AppBar(
        backgroundColor: AppTheme.veryLightGray,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: widget.showBackButton
            ? IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: Colors.black),
              )
            : null,
        title: const Text(
          'Hồ sơ năng lực',
          style: TextStyle(
            fontFamily: 'sans-serif',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Danh sách CV đã tải lên',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Quản lý các file PDF của bạn để ứng tuyển nhanh hơn.',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 15,
                          color: Color(0xFF7E8793),
                        ),
                      ),
                      const SizedBox(height: 18),
                      ..._files.map(
                        (file) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _PdfFileCard(file: file),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _pickPdfFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.upload_file),
                  label: const Text(
                    'Tải lên CV',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfFileItem {
  const _PdfFileItem({
    required this.name,
    required this.sizeLabel,
  });

  final String name;
  final String sizeLabel;
}

class _PdfFileCard extends StatelessWidget {
  const _PdfFileCard({required this.file});

  final _PdfFileItem file;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD8DDE3)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.picture_as_pdf, color: Colors.red, size: 26),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  file.sizeLabel,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 13,
                    color: Color(0xFF7E8793),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.more_vert, color: Color(0xFF7E8793)),
        ],
      ),
    );
  }
}
