import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/learner_identity.dart';
import 'core/app_identity.dart';

import 'features/dashboard/app_shell.dart';
import 'theme/theme_controller.dart';
import 'theme/app_home_scope.dart';
import 'core/app_startup.dart';

import 'theme/app_theme.dart';
import 'features/membership/membership_runtime.dart';
import 'features/membership/premium_welcome.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    StartupGate(
      initialize: () async {
        await LearnerIdentity.restore(await SharedPreferences.getInstance());
        final db = ExamDatabase();
        try {
          final notice = await prepareContent(db);
          return MyApp(
            syncService: SyncService(db),
            db: db,
            contentNotice: notice,
          );
        } catch (_) {
          await db.close();
          rethrow;
        }
      },
    ),
  );
}

class MyApp extends StatefulWidget {
  final SyncService syncService;
  final ExamDatabase db;
  final String? contentNotice;
  const MyApp({
    super.key,
    required this.syncService,
    required this.db,
    this.contentNotice,
  });
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final shellKey = GlobalKey<AppShellState>();
  final appearance = ThemeController();
  late final membership = MembershipRuntime.forApp();
  @override
  void initState() {
    super.initState();
    appearance.load().catchError((Object error) {
      debugPrint('Theme preference unavailable: $error');
    });
  }

  @override
  void dispose() {
    membership.dispose();
    appearance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appearance,
    builder: (context, _) => MaterialApp(
      builder: (context, child) => MembershipScope(
        runtime: membership,
        child: AppHomeScope(
          onHome: () => shellKey.currentState?.showToday(),
          child: child!,
        ),
      ),
      debugShowCheckedModeBanner: false,
      title: appName,
      theme: appearance.vibrant ? AppTheme.vibrantTheme : AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: appearance.mode,
      themeAnimationDuration:
          MediaQuery.maybeOf(context)?.disableAnimations == true
          ? Duration.zero
          : const Duration(milliseconds: 200),
      home: PremiumWelcome(
        child: AppShell(
          key: shellKey,
          db: widget.db,
          syncService: widget.syncService,
          appearance: appearance,
          contentNotice: widget.contentNotice,
        ),
      ),
    ),
  );
}
