import 'package:blue_connect/features/bluetooth/presentation/screens/device_connection_screen.dart';
import 'package:blue_connect/features/bluetooth/presentation/screens/device_scan_screen.dart';
import 'package:blue_connect/features/bluetooth/presentation/screens/gatt_services_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',

    routes: [
      GoRoute(
        path: '/',
        name: 'device-scan',
        builder: (context, state) {
          return const DeviceScanScreen();
        },
      ),
      GoRoute(
        name: 'device-connection',
        path: '/device/:deviceId',
        builder: (context, state) {
          final deviceId = state.pathParameters['deviceId']!;

          return DeviceConnectionScreen(deviceId: deviceId);
        },
      ),
      GoRoute(
        name: 'gatt-services-screen',
        path: '/device/:deviceId/:deviceName',
        builder: (context, state) {
          final deviceId = state.pathParameters['deviceId']!;
          final deviceName = state.pathParameters['deviceName']!;

          return GattServicesScreen(deviceId: deviceId, deviceName: deviceName);
        },
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});
