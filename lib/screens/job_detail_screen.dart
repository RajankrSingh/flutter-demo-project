import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/applied_jobs_provider.dart';
import '../providers/bookmarks_provider.dart';
import '../providers/jobs_provider.dart';
import '../providers/match_preferences_provider.dart';
import '../utils/job_matcher.dart';
import '../widgets/app_states.dart';

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context) {
    final jobs = context.watch<JobsProvider>();
    final bookmarks = context.watch<BookmarksProvider>();
    final appliedJobs = context.watch<AppliedJobsProvider>();
    final prefs = context.watch<MatchPreferencesProvider>().prefs;
    final job = jobs.jobById(jobId);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (jobs.isLoading && job == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const CenteredLoader(),
      );
    }
    if (job == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          title: 'Job not found',
          subtitle: 'This listing may have been removed from the demo dataset.',
          action: FilledButton(
            onPressed: () => context.pop(),
            child: const Text('Go back'),
          ),
        ),
      );
    }

    final saved = bookmarks.isBookmarked(job.id);
    final isApplied = appliedJobs.isApplied(job.id);
    final score = JobMatcher.scoreFor(job, prefs);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job details'),
        actions: [
          IconButton(
            tooltip: saved ? 'Remove bookmark' : 'Save job',
            onPressed: () => bookmarks.toggle(job.id),
            icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: isApplied
              ? null
              : () async {
                  await context.read<AppliedJobsProvider>().apply(job.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Applied for ${job.title}'),
                      behavior: SnackBarBehavior.floating,
                      action: SnackBarAction(
                        label: 'View',
                        onPressed: () => context.go('/applied'),
                      ),
                    ),
                  );
                },
          icon: Icon(
            isApplied ? Icons.check_circle_rounded : Icons.send_rounded,
          ),
          label: Text(isApplied ? 'Applied' : 'Apply now'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              Text(
                job.title,
                style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                job.companyName,
                style: text.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Smart match score: $score%',
                  style: text.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  Chip(
                    avatar: Icon(Icons.place_outlined, size: 18, color: scheme.primary),
                    label: Text(job.location),
                  ),
                  Chip(
                    avatar: Icon(Icons.schedule_rounded, size: 18, color: scheme.primary),
                    label: Text(job.jobType),
                  ),
                  Chip(
                    avatar: Icon(Icons.category_outlined, size: 18, color: scheme.primary),
                    label: Text(job.category),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                job.salaryRangeLabel,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 24),
              Text(
                'Role overview',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(job.description, style: text.bodyLarge),
              const SizedBox(height: 24),
              Text(
                'What you will bring',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ...job.requirements.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 20, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(r, style: text.bodyLarge)),
                    ],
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
