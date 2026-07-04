import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/change_pin_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/notifications/presentation/screens/notification_detail_screen.dart';
import '../../features/notifications/presentation/screens/notification_history_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/daycares/presentation/screens/daycare_list_screen.dart';
import '../../features/daycares/presentation/screens/add_daycare_screen.dart';
import '../../features/daycares/presentation/screens/daycare_detail_screen.dart';
import '../../features/children/presentation/screens/children_list_screen.dart';
import '../../features/children/presentation/screens/add_child_screen.dart';
import '../../features/children/presentation/screens/child_detail_screen.dart';
import '../../features/locations/presentation/screens/child_live_map_screen.dart';

class AppRouter {
  AppRouter._();

  // Llave global de navegación para enrutar desde servicios en segundo plano sin contexto
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/change-pin',
        builder: (context, state) => const ChangePinScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) {
          final daycareCode = state.uri.queryParameters['daycareCode'];
          final childCode = state.uri.queryParameters['childCode'];
          return NotificationHistoryScreen(daycareCode: daycareCode, childCode: childCode);
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) {
          final daycareCode = state.uri.queryParameters['daycareCode'];
          final childCode = state.uri.queryParameters['childCode'];
          return NotificationHistoryScreen(daycareCode: daycareCode, childCode: childCode);
        },
      ),
      GoRoute(
        path: '/notifications/:alertCode',
        builder: (context, state) {
          final alertCode = state.pathParameters['alertCode'] ?? '';
          return NotificationDetailScreen(alertId: alertCode);
        },
      ),
      GoRoute(
        path: '/detail/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return NotificationDetailScreen(alertId: id);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/device',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/daycares',
        builder: (context, state) => const DaycareListScreen(),
      ),
      GoRoute(
        path: '/daycares/add',
        builder: (context, state) => const AddDaycareScreen(),
      ),
      GoRoute(
        path: '/daycares/:code',
        builder: (context, state) {
          final code = state.pathParameters['code'] ?? '';
          return DaycareDetailScreen(daycareCode: code);
        },
      ),
      GoRoute(
        path: '/children',
        builder: (context, state) {
          final daycareCode = state.uri.queryParameters['daycareCode'];
          return ChildrenListScreen(initialDaycareCode: daycareCode);
        },
      ),
      GoRoute(
        path: '/children/add',
        builder: (context, state) {
          final daycareCode = state.uri.queryParameters['daycareCode'];
          return AddChildScreen(preselectedDaycareCode: daycareCode);
        },
      ),

      GoRoute(
        path: '/children/:code',
        builder: (context, state) {
          final code = state.pathParameters['code'] ?? '';
          return ChildDetailScreen(childCode: code);
        },
      ),
      GoRoute(
        path: '/children/:code/live-map',
        builder: (context, state) {
          final code = state.pathParameters['code'] ?? '';
          final daycareCode = state.uri.queryParameters['daycareCode'] ?? '';
          final childName = state.uri.queryParameters['childName'] ?? '';
          final daycareName = state.uri.queryParameters['daycareName'] ?? '';
          final alertMessage = state.uri.queryParameters['alertMessage'];
          return ChildLiveMapScreen(
            childCode: code,
            daycareCode: daycareCode,
            childName: childName,
            daycareName: daycareName,
            alertMessage: alertMessage,
          );
        },
      ),
    ],
  );
}
