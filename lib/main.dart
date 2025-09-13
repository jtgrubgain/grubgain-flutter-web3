import 'package:app/ui/screens/splash/splash.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: '', debugShowCheckedModeBanner: false, theme: ThemeData(), home: const SplashScreen());
  }
}
