import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'services/feature_service.dart';

class SavedSearchesScreen extends StatefulWidget {
  const SavedSearchesScreen({Key? key}) : super(key: key);

  @override
  State<SavedSearchesScreen> createState() => _SavedSearchesScreenState();
}

class _SavedSearchesScreenState extends State<SavedSearchesScreen> {
  late Future<List<SavedSearchData>> _searchesFuture;

  @override
  void initState() {
    super.initState();
    _searchesFuture = FeatureService.fetchSavedSearches();
  }

  Future<void> _reload() async {
    setState(() {
      _searchesFuture = FeatureService.fetchSavedSearches();
    });
  }

  Future<void> _deleteSearch(int id) async {
    try {
      await FeatureService.deleteSavedSearch(id);
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã xóa tìm kiếm đã lưu')),
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  void _runSearch(SavedSearchData search) {
    Navigator.pushNamed(
      context,
      AppRoutes.searchResults,
      arguments: <String, String?>{
        'query': search.keyword,
        'location': search.location,
        'salary': search.salaryRange,
        'category': search.category,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm đã lưu'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
              await Navigator.pushNamed(context, AppRoutes.createSavedSearch).then((_) => _reload());
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: FutureBuilder<List<SavedSearchData>>(
        future: _searchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final searches = snapshot.data ?? <SavedSearchData>[];
          if (searches.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Chưa có tìm kiếm đã lưu'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () async {
                        await Navigator.pushNamed(context, AppRoutes.createSavedSearch).then((_) => _reload());
                      },
                      child: const Text('Tạo tìm kiếm mới'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: searches.length,
              itemBuilder: (context, index) => _buildSearchCard(searches[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchCard(SavedSearchData search) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(search.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                [search.keyword, search.location, search.category, search.salaryRange]
                    .where((value) => value.trim().isNotEmpty)
                    .join(' • '),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          PopupMenuButton<String>(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'run', child: Text('Chạy tìm kiếm')),
              const PopupMenuItem(value: 'delete', child: Text('Xóa')),
            ],
            onSelected: (value) {
              if (value == 'run') {
                _runSearch(search);
              }
              if (value == 'delete') {
                _deleteSearch(search.id);
              }
            },
          ),
        ],
      ),
    );
  }
}
