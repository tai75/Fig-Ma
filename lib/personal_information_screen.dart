import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'custom_widgets.dart';
import 'education_screen.dart';
import 'main_wrapper.dart';
import 'services/auth_service.dart';
import 'services/profile_setup_summary_service.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({
    super.key,
    this.openedFromSettings = false,
  });

  final bool openedFromSettings;

  @override
  State<PersonalInformationScreen> createState() => _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillFromSavedUser();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _pinController.dispose();
    _locationController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  Future<void> _prefillFromSavedUser() async {
    final user = await AuthService.getSavedUser();
    if (!mounted || user == null) return;

    _nameController.text = user['name']?.toString() ?? '';
    _phoneController.text = user['phone']?.toString() ?? '';
    _emailController.text = user['email']?.toString() ?? '';
    _locationController.text = user['address']?.toString() ?? '';
  }

  Future<void> _saveAndContinue() async {
    final payload = <String, dynamic>{
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'age': _ageController.text.trim(),
      'gender': _genderController.text.trim(),
      'pin': _pinController.text.trim(),
      'location': _locationController.text.trim(),
      'street': _streetController.text.trim(),
    };

    await ProfileSetupSummaryService.savePersonalInfo(payload);

    final name = payload['name']?.toString() ?? '';
    final email = payload['email']?.toString() ?? '';
    final phone = payload['phone']?.toString() ?? '';
    final address = payload['location']?.toString() ?? '';

    if (name.isNotEmpty || email.isNotEmpty || phone.isNotEmpty || address.isNotEmpty) {
      await AuthService.updateCurrentUserProfile(
        name: name.isEmpty ? null : name,
        email: email.isEmpty ? null : email,
        phone: phone.isEmpty ? null : phone,
        address: address.isEmpty ? null : address,
      );
    }

    if (!mounted) return;

    Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (_) => EducationScreen(
          openedFromSettings: widget.openedFromSettings,
        ),
      ),
    );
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
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: Colors.black),
          ),
          titleSpacing: 0,
          title: const Text(
            'Thiết lập hồ sơ của bạn',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: const LinearProgressIndicator(
                    value: 0.2,
                    minHeight: 6,
                    color: AppTheme.primaryBlue,
                    backgroundColor: Color(0xFFDADDE2),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Thông tin cá nhân',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: '',
                  hintText: 'Tên',
                  icon: Icons.person_outline,
                  controller: _nameController,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: '',
                  hintText: 'Số điện thoại',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  controller: _phoneController,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: '',
                  hintText: 'Email',
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: '',
                  hintText: 'Tuổi',
                  icon: Icons.person_outline,
                  keyboardType: TextInputType.number,
                  controller: _ageController,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: '',
                  hintText: 'Giới tính',
                  icon: Icons.wc,
                  controller: _genderController,
                ),
                const SizedBox(height: 22),
                const Text(
                  'Địa chỉ',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: '',
                  hintText: 'Mã PIN',
                  icon: Icons.location_on_outlined,
                  keyboardType: TextInputType.number,
                  controller: _pinController,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: '',
                  hintText: 'Địa điểm',
                  icon: Icons.location_city_outlined,
                  controller: _locationController,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: '',
                  hintText: 'Số căn hộ, tên phố',
                  icon: Icons.home_outlined,
                  controller: _streetController,
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  text: 'Lưu & Tiếp tục',
                  onPressed: _saveAndContinue,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        CupertinoPageRoute<void>(builder: (_) => const MainWrapper()),
                        (route) => false,
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFB5B5B5),
                    ),
                    child: const Text(
                      'Bỏ qua ngay bây giờ',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}