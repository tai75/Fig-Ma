import 'package:flutter/material.dart';

import 'job_detail_screen.dart';
import 'job_model.dart';
import 'services/feature_service.dart';

class SearchResultsScreen extends StatefulWidget {
  final String query;
  final String? location;
  final String? salary;
  final String? category;
  final String? experience;
  final String? employmentTypes;
  final double? minSalary;
  final double? maxSalary;

  const SearchResultsScreen({
    Key? key,
    required this.query,
    this.location,
    this.salary,
    this.category,
    this.experience,
    this.employmentTypes,
    this.minSalary,
    this.maxSalary,
  }) : super(key: key);

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late Future<List<JobData>> _futureJobs;

  @override
  void initState() {
    super.initState();
    _futureJobs = FeatureService.searchJobs(
      keyword: widget.query,
      location: widget.location,
      salary: widget.salary,
      category: widget.category,
      experience: widget.experience,
      employmentTypes: widget.employmentTypes,
      minSalary: widget.minSalary,
      maxSalary: widget.maxSalary,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kết quả tìm kiếm: ${widget.query.isEmpty ? 'Tất cả' : widget.query}'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _futureJobs = FeatureService.searchJobs(
                  keyword: widget.query,
                  location: widget.location,
                  salary: widget.salary,
                  category: widget.category,
                  experience: widget.experience,
                  employmentTypes: widget.employmentTypes,
                  minSalary: widget.minSalary,
                  maxSalary: widget.maxSalary,
                );
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<JobData>>(
        future: _futureJobs,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final jobs = snapshot.data ?? <JobData>[];
          if (jobs.isEmpty) {
            return const Center(child: Text('Không tìm thấy công việc phù hợp'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.location != null || widget.salary != null || widget.category != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (widget.location != null && widget.location!.isNotEmpty)
                        Chip(label: Text(widget.location!)),
                      if (widget.salary != null && widget.salary!.isNotEmpty)
                        Chip(label: Text(widget.salary!)),
                      if (widget.category != null && widget.category!.isNotEmpty)
                        Chip(label: Text(widget.category!)),
                      if (widget.experience != null && widget.experience!.isNotEmpty)
                        Chip(label: Text(widget.experience!)),
                      if (widget.employmentTypes != null && widget.employmentTypes!.isNotEmpty)
                        Chip(label: Text(widget.employmentTypes!)),
                      if (widget.minSalary != null || widget.maxSalary != null)
                        Chip(label: Text('${widget.minSalary?.toStringAsFixed(0) ?? '0'} - ${widget.maxSalary?.toStringAsFixed(0) ?? '50'} triệu')),
                    ],
                  ),
                ),
              ...jobs.map((job) => _buildResultCard(context, job)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, JobData job) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => JobDetailScreen(job: job)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.business, color: Colors.orange),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(job.company, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                Icon(job.isSaved ? Icons.bookmark : Icons.bookmark_border, color: job.isSaved ? Colors.amber : Colors.grey),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(job.location, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(width: 16),
                const Icon(Icons.attach_money, size: 16, color: Colors.green),
                const SizedBox(width: 4),
                Text(job.salary, style: const TextStyle(fontSize: 12, color: Colors.green)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
