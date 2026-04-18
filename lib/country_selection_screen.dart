import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'app_theme.dart';
import 'auth_guard.dart';
import 'custom_widgets.dart';
import 'main_wrapper.dart';
import 'personal_information_screen.dart';
import 'services/profile_setup_summary_service.dart';

class CountrySelectionScreen extends StatefulWidget {
  const CountrySelectionScreen({
    super.key,
    this.openedFromSettings = false,
  });

  final bool openedFromSettings;

  @override
  State<CountrySelectionScreen> createState() => _CountrySelectionScreenState();
}

class _CountrySelectionScreenState extends State<CountrySelectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<_CountryItem> _countries = const [
    _CountryItem(flag: '🇦🇫', name: 'Afghanistan'),
    _CountryItem(flag: '🇦🇱', name: 'Albania'),
    _CountryItem(flag: '🇩🇿', name: 'Algeria'),
    _CountryItem(flag: '🇦🇩', name: 'Andorra'),
    _CountryItem(flag: '🇦🇴', name: 'Angola'),
    _CountryItem(flag: '🇦🇬', name: 'Antigua and Barbuda'),
    _CountryItem(flag: '🇻🇳', name: 'VietNam'),
    _CountryItem(flag: '🇮🇩', name: 'Indonesia'),
    _CountryItem(flag: '🇨🇳', name: 'China'),
    _CountryItem(flag: '🇱🇦', name: 'Laos'),
    _CountryItem(flag: '🇹🇭', name: 'Thailand'),
    _CountryItem(flag: '🇮🇱', name: 'Israel'),
  ];

  String? _selectedCountry;
  String _query = '';

  List<_CountryItem> get _filteredCountries {
    final String normalizedQuery = _query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return _countries;
    }
    return _countries
        .where((item) => item.name.toLowerCase().contains(normalizedQuery))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          titleSpacing: 0,
          centerTitle: false,
          title: const Text(
            'Chọn quốc gia của bạn',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 38,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
            children: [
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _query = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm',
                  hintStyle: const TextStyle(
                    fontFamily: 'sans-serif',
                    color: Color(0xFFB2B2B2),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF1F2F4),
                  prefixIcon: const Icon(Icons.search, color: Colors.black87),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryBlue,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: RadioGroup<String>(
                    groupValue: _selectedCountry,
                    onChanged: (value) {
                      setState(() {
                        _selectedCountry = value;
                      });
                    },
                    child: Column(
                      children: _filteredCountries.map((country) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFD1D3D7)),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  country.flag,
                                  style: const TextStyle(fontSize: 34),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    country.name,
                                    style: const TextStyle(
                                      fontFamily: 'sans-serif',
                                      fontSize: 32,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Radio<String>(
                                  value: country.name,
                                  activeColor: AppTheme.primaryBlue,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                text: 'Tiếp tục',
                onPressed: () async {
                  final selected = (_selectedCountry ?? '').trim();
                  if (selected.isNotEmpty) {
                    await ProfileSetupSummaryService.saveCountry(selected);
                  }
                  if (!context.mounted) return;

                  Navigator.push(
                    context,
                    CupertinoPageRoute<void>(
                      builder: (_) => PersonalInformationScreen(
                        openedFromSettings: widget.openedFromSettings,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute<void>(builder: (_) => const MainWrapper()),
                    (route) => false,
                  );
                },
                style: TextButton.styleFrom(foregroundColor: const Color(0xFFB5B5B5)),
                child: const Text(
                  'Bỏ qua',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountryItem {
  const _CountryItem({
    required this.flag,
    required this.name,
  });

  final String flag;
  final String name;
}