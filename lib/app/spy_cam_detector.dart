import 'package:flutter/material.dart';
import 'main_page.dart';

class SpyCamDetectorApp extends StatelessWidget {
  const SpyCamDetectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spy Camera Detector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blueGrey,
        scaffoldBackgroundColor: const Color(0xFF0B0E13),
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}
