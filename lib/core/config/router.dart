import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/screens/sign_in_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/focus/screens/focus_screen.dart';
import '../../features/speak/screens/speak_screen.dart';
import '../../features/create/screens/create_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../services/auth_service.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isLoggingIn = state.matchedLocation == '/sign-in';

      if (!isLoggedIn && !isLoggingIn) {
        return '/sign-in';
      }

      if (isLoggedIn && isLoggingIn) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/sign-in',
        name: 'sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/focus',
        name: 'focus',
        builder: (context, state) {
          final lessonId = state.uri.queryParameters['lessonId'];
          return FocusScreen(lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/speak',
        name: 'speak',
        builder: (context, state) {
          final lessonId = state.uri.queryParameters['lessonId'];
          return SpeakScreen(lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/create',
        name: 'create',
        builder: (context, state) {
          final lessonId = state.uri.queryParameters['lessonId'];
          return CreateScreen(lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.matchedLocation}'),
      ),
    ),
  );
});
