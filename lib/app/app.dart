import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../features/dashboard/today_screen.dart';
import '../features/goals/goal_screens.dart';
import '../features/habits/habit_form.dart';
import 'theme.dart';

GoRouter buildRouter() => GoRouter(
      initialLocation: '/',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => Scaffold(
            body: shell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: shell.goBranch,
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.today_outlined), label: "Aujourd'hui"),
                NavigationDestination(
                    icon: Icon(Icons.flag_outlined), label: 'Objectifs'),
              ],
            ),
          ),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/', builder: (_, __) => const TodayScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/goals', builder: (_, __) => const GoalsScreen()),
            ]),
          ],
        ),
        GoRoute(path: '/goal/new', builder: (_, __) => const GoalForm()),
        GoRoute(
          path: '/goal/:id',
          builder: (_, s) => GoalDetail(id: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/goal/:id/edit',
          builder: (_, s) => GoalForm(id: s.pathParameters['id']),
        ),
        GoRoute(
          path: '/habit/new',
          builder: (_, s) => HabitForm(goalId: s.uri.queryParameters['goal']),
        ),
        GoRoute(
          path: '/habit/:id',
          builder: (_, s) => HabitForm(id: s.pathParameters['id']),
        ),
      ],
    );

class BecomeBetterApp extends StatefulWidget {
  const BecomeBetterApp({super.key});

  @override
  State<BecomeBetterApp> createState() => _BecomeBetterAppState();
}

class _BecomeBetterAppState extends State<BecomeBetterApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Become Better',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: _router,
      );
}
