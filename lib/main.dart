import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MilkDairyApp());
}

class MilkDairyApp extends StatelessWidget {
  const MilkDairyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Milk Dairy',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const SplashScreen(),
    );
  }
}