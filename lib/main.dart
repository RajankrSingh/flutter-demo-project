import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'providers/applied_jobs_provider.dart';
import 'providers/bookmarks_provider.dart';
import 'providers/jobs_provider.dart';
import 'providers/match_preferences_provider.dart';
import 'providers/session_provider.dart';
import 'providers/theme_provider.dart';
import 'router/app_router.dart';
import 'services/job_api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final session = SessionProvider();
  final bookmarks = BookmarksProvider();
  final appliedJobs = AppliedJobsProvider();
  final matchPreferences = MatchPreferencesProvider();
  final theme = ThemeProvider();
  final jobs = JobsProvider(JobApiService());

  await Future.wait([
    session.load(),
    bookmarks.load(),
    appliedJobs.load(),
    matchPreferences.load(),
    theme.load(),
  ]);

  final router = createAppRouter(session);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: session),
        ChangeNotifierProvider.value(value: bookmarks),
        ChangeNotifierProvider.value(value: appliedJobs),
        ChangeNotifierProvider.value(value: matchPreferences),
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: jobs),
      ],
      child: TradeJobsApp(router: router),
    ),
  );
}

class TradeJobsApp extends StatelessWidget {
  const TradeJobsApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, theme, _) {
        return MaterialApp.router(
          title: 'TradeShift Jobs',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: theme.mode,
          routerConfig: router,
        );
      },
    );
  }
}
