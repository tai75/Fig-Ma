import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';

class PortfolioManagementScreen extends StatefulWidget {
  const PortfolioManagementScreen({super.key});

  @override
  State<PortfolioManagementScreen> createState() =>
      _PortfolioManagementScreenState();
}

class _PortfolioManagementScreenState extends State<PortfolioManagementScreen> {
  final List<_PortfolioFileItem> _files = [
    const _PortfolioFileItem(name: 'HoangBao_CV.pdf', sizeLabel: '867 KB'),
    const _PortfolioFileItem(name: 'CoverLetter.docx', sizeLabel: '214 KB'),
    const _PortfolioFileItem(name: 'ProjectNotes.doc', sizeLabel: '392 KB'),
  ];

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx'],
      allowMultiple: true,
      withData: false,
    );

    if (!mounted || result == null || result.files.isEmpty) {
      return;
    }

    setState(() {
      for (final file in result.files.reversed) {
        _files.insert(
          0,
          _PortfolioFileItem(
            name: file.name,
            sizeLabel: file.size > 0 ? _formatBytes(file.size) : 'Không xác định',
          ),
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã chọn ${result.files.length} file từ bộ nhớ máy'),
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: Scaffold(
        backgroundColor: AppTheme.veryLightGray,
        appBar: AppBar(
          backgroundColor: AppTheme.veryLightGray,
          elevation: 0,
          scrolledUnderElevation: 0,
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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                children: [
                  const Text(
                    'Tệp đã tải lên',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Quản lý CV và tài liệu portfolio của bạn (PDF/DOC).',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 14,
                      color: Color(0xFF7E8793),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ..._files.map(
                    (file) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PortfolioFileCard(file: file),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _pickFiles,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.upload_file),
                  label: const Text(
                    'Tải lên',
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
      ),
    );
  }
}

class _PortfolioFileItem {
  const _PortfolioFileItem({
    required this.name,
    required this.sizeLabel,
  });

  final String name;
  final String sizeLabel;

  String get extension {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == name.length - 1) {
      return '';
    }
    return name.substring(dotIndex + 1).toLowerCase();
  }
}

class _PortfolioFileCard extends StatelessWidget {
  const _PortfolioFileCard({required this.file});

  final _PortfolioFileItem file;

  @override
  Widget build(BuildContext context) {
    final iconData = _fileFormatIcon(file.extension);
    final iconColor = _fileFormatColor(file.extension);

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
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(iconData, color: iconColor, size: 26),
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
                  '${file.extension.toUpperCase()}  •  ${file.sizeLabel}',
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

  IconData _fileFormatIcon(String extension) {
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _fileFormatColor(String extension) {
    switch (extension) {
      case 'pdf':
        return const Color(0xFFDC2626);
      case 'doc':
      case 'docx':
        return const Color(0xFF2563EB);
      default:
        return const Color(0xFF64748B);
    }
  }
}