import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pyventure/core/services/hive_service.dart';
import 'package:pyventure/features/code_runner/presentation/code_runner_screen.dart';
import 'package:pyventure/features/home/presentation/home_screen.dart';
import 'package:pyventure/features/lessons/presentation/chapter_screen.dart';
import 'package:pyventure/features/lessons/presentation/lesson_screen.dart';
import 'package:pyventure/features/onboarding/presentation/onboarding_screen.dart';
import 'package:pyventure/features/profile/presentation/profile_screen.dart';
import 'package:pyventure/core/widgets/shell_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: HiveService.hasCompletedOnboarding ? '/' : '/onboarding',
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => ShellScaffold(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/chapters',
          builder: (context, state) => const ChapterScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/lesson/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final lessonId = state.pathParameters['id']!;
        return LessonScreen(lessonId: lessonId);
      },
    ),
    GoRoute(
      path: '/code-runner',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CodeRunnerScreen(),
    ),
  ],
);
