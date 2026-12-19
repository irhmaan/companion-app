import 'package:blue_connect/features/screens/device_screen.dart';
import 'package:blue_connect/features/screens/scan_screen.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const DeviceScreen()),
    GoRoute(path: '/scan', builder: (context, state) => const ScanScreen()),
  ],
);
