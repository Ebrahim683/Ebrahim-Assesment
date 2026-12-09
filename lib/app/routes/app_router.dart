import 'package:ebrahim_assesmnent/features/notices/presentation/screens/notices_screen.dart';
import 'package:go_router/go_router.dart';

/// Declarative routing configuration for the single-screen Notices app.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
  ],
);
