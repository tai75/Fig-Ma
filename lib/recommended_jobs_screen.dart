import 'package:flutter/material.dart';

import 'job_detail_screen.dart';
import 'job_model.dart';
import 'services/job_service.dart';

class RecommendedJobsScreen extends StatefulWidget {
  const RecommendedJobsScreen({Key? key}) : super(key: key);

  @override
  State<RecommendedJobsScreen> createState() => _RecommendedJobsScreenState();
}

class _RecommendedJobsScreenState extends State<RecommendedJobsScreen> {
  late Future<List<JobData>> _futureJobs;

  @override
  void initState() {
    super.initState();
    _futureJobs = JobService.fetchJobs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Công việc được đề xuất'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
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
          final preferredCategories = jobs.where((job) => job.isSaved || job.isApplied).map((job) => job.category).toSet();
          final sortedJobs = [...jobs]..sort((a, b) => _recommendationScore(b, preferredCategories).compareTo(_recommendationScore(a, preferredCategories)));

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _futureJobs = JobService.fetchJobs();
              });
              await _futureJobs;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedJobs.length,
              itemBuilder: (context, index) => _buildJobCard(context, sortedJobs[index], preferredCategories),
            ),
          );
        },
      ),
    );
  }

  int _salaryScore(JobData job) {
    final numbers = RegExp(r'\d+').allMatches(job.salary.replaceAll(',', '')).map((match) {
      return int.tryParse(match.group(0) ?? '') ?? 0;
    }).toList();
    if (numbers.isEmpty) return 0;
    return numbers.first;
  }

  int _recommendationScore(JobData job, Set<String> preferredCategories) {
    var score = _salaryScore(job);
    if (preferredCategories.contains(job.category)) {
      score += 100;
    }
    if (job.isSaved) score += 25;
    if (job.isApplied) score -= 10;
    return score;
  }

  Widget _buildJobCard(BuildContext context, JobData job, Set<String> preferredCategories) {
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
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.business, color: Colors.green),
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
                Icon(
                  preferredCategories.contains(job.category) ? Icons.star : Icons.star_border,
                  size: 20,
                  color: Colors.amber,
                ),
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
