
import 'package:flutter/material.dart';
import 'screens/dashboard.dart';

void main() => runApp(const WiFiApp());

class WiFiApp extends StatelessWidget {
  const WiFiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WiFi Management',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
      ),
      home: const Dashboard(),
    );
  }
}
