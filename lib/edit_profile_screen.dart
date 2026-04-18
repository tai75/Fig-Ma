import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'custom_widgets.dart';
import 'services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  /// Cập nhật profile qua service
  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();

    // Kiểm tra input
    if (name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập tên và email'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await AuthService.updateCurrentUserProfile(
        name: name,
        email: email,
        phone: phone,
        address: address,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Cập nhật thành công'),
            backgroundColor: Colors.green,
          ),
        );
        // Pop back sau 500ms
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) Navigator.pop(context);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Cập nhật thất bại'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      final localUser = await AuthService.getSavedUser();
      if (localUser != null) {
        _nameController.text = localUser['name']?.toString() ?? '';
        _emailController.text = localUser['email']?.toString() ?? '';
        _phoneController.text = localUser['phone']?.toString() ?? '';
        _addressController.text = localUser['address']?.toString() ?? '';
      }

      final response = await AuthService.getCurrentUserProfile();
      if (!mounted) return;

      if (response['success'] == true && response['data'] is Map<String, dynamic>) {
        final data = response['data'] as Map<String, dynamic>;
        _nameController.text = data['name']?.toString() ?? _nameController.text;
        _emailController.text = data['email']?.toString() ?? _emailController.text;
        _phoneController.text = data['phone']?.toString() ?? _phoneController.text;
        _addressController.text = data['address']?.toString() ?? _addressController.text;
      }
    } catch (_) {
      // Keep local profile values if remote load fails.
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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
            'Chỉnh sửa hồ sơ',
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
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Tên',
                      hintText: 'Nhập họ và tên',
                      icon: Icons.person_outline,
                      controller: _nameController,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Email',
                      hintText: 'Nhập email',
                      icon: Icons.email_outlined,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Số điện thoại',
                      hintText: 'Nhập số điện thoại',
                      icon: Icons.phone_outlined,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Địa chỉ',
                      hintText: 'Nhập địa chỉ',
                      icon: Icons.location_on_outlined,
                      controller: _addressController,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: _isLoading
                  ? const CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                    )
                  : PrimaryButton(
                      text: 'Lưu thay đổi',
                      onPressed: _saveProfile,
                    ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}