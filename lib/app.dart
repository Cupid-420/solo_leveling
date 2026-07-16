import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/local_auth_repository.dart';
import 'data/repositories/local_goal_repository.dart';
import 'data/repositories/local_habit_repository.dart';
import 'data/repositories/local_task_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/goal_provider.dart';
import 'providers/habit_provider.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash/splash_screen.dart';

/// Root widget. All repository -> provider wiring happens here, in
/// exactly one place. To move a feature to Firebase later, swap the
/// repository instance passed into its provider (e.g. replace
/// `LocalAuthRepository()` with `FirebaseAuthRepository()`) - nothing
/// else in the app needs to change, because every screen only ever
/// depends on the abstract provider, never the repository directly.
class SoloLevelingApp extends StatelessWidget {
  const SoloLevelingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(LocalAuthRepository())),
        ChangeNotifierProvider(create: (_) => TaskProvider(LocalTaskRepository())),
        ChangeNotifierProvider(create: (_) => HabitProvider(LocalHabitRepository())),
        ChangeNotifierProvider(create: (_) => GoalProvider(LocalGoalRepository())),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeProvider.mode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
