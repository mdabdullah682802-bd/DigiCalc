import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_providers.dart';
import '../../features/authentication/application/auth_controller.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/dashboard/presentation/app_analytics_screen.dart';
import '../../features/dashboard/presentation/behaviour_insights_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/dashboard/presentation/reports_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/productivity/presentation/app_blocking_screen.dart';
import '../../features/productivity/presentation/detox_screen.dart';
import '../../features/productivity/presentation/focus_mode_screen.dart';
import '../../features/productivity/presentation/goals_rewards_screen.dart';
import '../../features/productivity/presentation/habits_screen.dart';
import '../../features/productivity/presentation/productivity_screen.dart';
import '../../features/productivity/presentation/tasks_screen.dart';
import '../../features/settings/presentation/appearance_settings_screen.dart';
import '../../features/settings/presentation/backup_sync_screen.dart';
import '../../features/settings/presentation/general_settings_screen.dart';
import '../../features/settings/presentation/notification_settings_screen.dart';
import '../../features/settings/presentation/privacy_permissions_screen.dart';
import '../../features/settings/presentation/profile_settings_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/study/presentation/exams_assignments_screen.dart';
import '../../features/study/presentation/notes_screen.dart';
import '../../features/study/presentation/study_planner_screen.dart';
import '../../features/study/presentation/study_screen.dart';
import '../../features/study/presentation/study_timer_screen.dart';
import '../../features/study/presentation/study_tools_screen.dart';
import '../../features/study/presentation/subjects_screen.dart';
import 'main_shell_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);
  final onboardingDone = ref.watch(onboardingCompletedProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      final location = state.matchedLocation;

      if (authState.status == AuthStatus.initializing) {
        return location == '/splash' ? null : '/splash';
      }

      if (!onboardingDone) {
        return location == '/onboarding' ? null : '/onboarding';
      }

      final isAuthRoute = location == '/login' ||
          location == '/register' ||
          location == '/forgot-password';

      if (authState.status == AuthStatus.unauthenticated) {
        return isAuthRoute ? null : '/login';
      }

      if (authState.status == AuthStatus.authenticated &&
          (isAuthRoute || location == '/onboarding' || location == '/splash')) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'apps',
                    builder: (context, state) => const AppAnalyticsScreen(),
                  ),
                  GoRoute(
                    path: 'insights',
                    builder: (context, state) =>
                        const BehaviourInsightsScreen(),
                  ),
                  GoRoute(
                    path: 'reports',
                    builder: (context, state) => const ReportsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/productivity',
                builder: (context, state) => const ProductivityScreen(),
                routes: [
                  GoRoute(
                    path: 'focus',
                    builder: (context, state) => const FocusModeScreen(),
                  ),
                  GoRoute(
                    path: 'blocking',
                    builder: (context, state) => const AppBlockingScreen(),
                  ),
                  GoRoute(
                    path: 'tasks',
                    builder: (context, state) => const TasksScreen(),
                  ),
                  GoRoute(
                    path: 'habits',
                    builder: (context, state) => const HabitsScreen(),
                  ),
                  GoRoute(
                    path: 'goals',
                    builder: (context, state) => const GoalsRewardsScreen(),
                  ),
                  GoRoute(
                    path: 'detox',
                    builder: (context, state) => const DetoxScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/study',
                builder: (context, state) => const StudyScreen(),
                routes: [
                  GoRoute(
                    path: 'planner',
                    builder: (context, state) => const StudyPlannerScreen(),
                  ),
                  GoRoute(
                    path: 'timer',
                    builder: (context, state) => const StudyTimerScreen(),
                  ),
                  GoRoute(
                    path: 'subjects',
                    builder: (context, state) => const SubjectsScreen(),
                  ),
                  GoRoute(
                    path: 'notes',
                    builder: (context, state) => const NotesScreen(),
                  ),
                  GoRoute(
                    path: 'exams',
                    builder: (context, state) =>
                        const ExamsAssignmentsScreen(),
                  ),
                  GoRoute(
                    path: 'tools',
                    builder: (context, state) => const StudyToolsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/setting',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'profile',
                    builder: (context, state) => const ProfileSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'appearance',
                    builder: (context, state) =>
                        const AppearanceSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    builder: (context, state) =>
                        const NotificationSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'privacy',
                    builder: (context, state) =>
                        const PrivacyPermissionsScreen(),
                  ),
                  GoRoute(
                    path: 'backup',
                    builder: (context, state) => const BackupSyncScreen(),
                  ),
                  GoRoute(
                    path: 'general',
                    builder: (context, state) => const GeneralSettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 72,
              width: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text('DigiCalc', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 20),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}
