import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/jobs_provider.dart';
import '../providers/match_preferences_provider.dart';
import '../utils/job_matcher.dart';
import '../widgets/app_states.dart';
import '../widgets/job_card.dart';

class JobsListScreen extends StatefulWidget {
  const JobsListScreen({super.key});

  @override
  State<JobsListScreen> createState() => _JobsListScreenState();
}

class _JobsListScreenState extends State<JobsListScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final jobs = context.read<JobsProvider>();
      if (jobs.allJobs.isEmpty && !jobs.isLoading) {
        jobs.refresh();
      }
    });
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.pixels > pos.maxScrollExtent - 320) {
      context.read<JobsProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final jobs = context.watch<JobsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Open roles near you'),
        actions: [
          IconButton(
            tooltip: 'Search & filters',
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: scheme.primary,
        onRefresh: jobs.refresh,
        child: _buildBody(context, jobs),
      ),
    );
  }

  Widget _buildBody(BuildContext context, JobsProvider jobs) {
    if (jobs.isLoading && jobs.allJobs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          CenteredLoader(message: 'Fetching fresh openings…'),
        ],
      );
    }
    if (jobs.errorMessage != null && jobs.allJobs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          ErrorState(
            message: jobs.errorMessage!,
            onRetry: jobs.refresh,
          ),
        ],
      );
    }
    if (jobs.filteredTotal == 0) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          EmptyState(
            title: 'No roles match your filters',
            subtitle:
                'Try widening the salary band, clearing job type, or searching a different keyword.',
            action: OutlinedButton.icon(
              onPressed: () => context.push('/search'),
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Adjust filters'),
            ),
          ),
        ],
      );
    }

    final prefs = context.watch<MatchPreferencesProvider>().prefs;
    final list = jobs.visibleJobs.toList()
      ..sort((a, b) => JobMatcher.scoreFor(b, prefs).compareTo(JobMatcher.scoreFor(a, prefs)));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24, top: 8),
          itemCount: list.length + (jobs.canLoadMore || jobs.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= list.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: jobs.isLoadingMore
                      ? const SizedBox(
                          height: 28,
                          width: 28,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const SizedBox.shrink(),
                ),
              );
            }
            return JobCard(job: list[index]);
          },
        ),
      ),
    );
  }
}
