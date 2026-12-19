import 'package:blue_connect/app/router/app_router.dart';
import 'package:flutter/material.dart';

class BlueConnectApp extends StatelessWidget {
  const BlueConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ESP32 Remote',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050505),
      ),
      routerConfig: appRouter,
    );
  }
}
