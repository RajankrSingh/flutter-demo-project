import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../providers/bookmarks_provider.dart';
import '../providers/match_preferences_provider.dart';
import '../utils/job_matcher.dart';

class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job, this.dense = false});

  final Job job;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final bookmarks = context.watch<BookmarksProvider>();
    final matchPrefs = context.watch<MatchPreferencesProvider>().prefs;
    final saved = bookmarks.isBookmarked(job.id);
    final score = JobMatcher.scoreFor(job, matchPrefs);

    return Card(
      margin: EdgeInsets.symmetric(horizontal: dense ? 0 : 16, vertical: 8),
      child: InkWell(
        onTap: () => context.push('/job/${job.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          job.companyName,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Match $score%',
                            style: text.labelLarge?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: saved ? 'Remove bookmark' : 'Save job',
                    onPressed: () => bookmarks.toggle(job.id),
                    icon: Icon(
                      saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(
                    icon: Icons.place_outlined,
                    label: job.location,
                  ),
                  _MetaChip(
                    icon: Icons.payments_outlined,
                    label: job.salaryRangeLabel,
                  ),
                  _MetaChip(
                    icon: Icons.schedule_rounded,
                    label: job.jobType,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                job.category,
                style: text.labelLarge?.copyWith(color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

