import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/applied_jobs_provider.dart';
import '../providers/jobs_provider.dart';
import '../widgets/app_states.dart';
import '../widgets/job_card.dart';

class AppliedJobsScreen extends StatelessWidget {
  const AppliedJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobs = context.watch<JobsProvider>();
    final applied = context.watch<AppliedJobsProvider>();
    final appliedJobs = jobs.allJobs
        .where((j) => applied.isApplied(j.id))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Applied jobs'),
      ),
      body: jobs.isLoading && jobs.allJobs.isEmpty
          ? const CenteredLoader(message: 'Loading jobs...')
          : appliedJobs.isEmpty
              ? EmptyState(
                  title: 'No applications yet',
                  subtitle:
                      'Apply to any job listing and it will appear here for tracking.',
                  icon: Icons.assignment_outlined,
                  action: FilledButton.tonalIcon(
                    onPressed: () => context.go('/jobs'),
                    icon: const Icon(Icons.work_outline_rounded),
                    label: const Text('Browse jobs'),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24, top: 8),
                      itemCount: appliedJobs.length,
                      itemBuilder: (context, i) => JobCard(job: appliedJobs[i]),
                    ),
                  ),
                ),
    );
  }
}
