import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/bookmarks_provider.dart';
import '../providers/jobs_provider.dart';
import '../widgets/app_states.dart';
import '../widgets/job_card.dart';

class SavedJobsScreen extends StatelessWidget {
  const SavedJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobs = context.watch<JobsProvider>();
    final bookmarks = context.watch<BookmarksProvider>();
    final saved = jobs.allJobs
        .where((j) => bookmarks.isBookmarked(j.id))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved jobs'),
      ),
      body: jobs.isLoading && jobs.allJobs.isEmpty
          ? const CenteredLoader(message: 'Loading jobs…')
          : saved.isEmpty
              ? EmptyState(
                  title: 'No saved jobs yet',
                  subtitle:
                      'Tap the bookmark on any listing to keep it here for quick access.',
                  icon: Icons.bookmark_add_outlined,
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
                      itemCount: saved.length,
                      itemBuilder: (context, i) => JobCard(job: saved[i]),
                    ),
                  ),
                ),
    );
  }
}
