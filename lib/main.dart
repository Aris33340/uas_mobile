import 'package:flutter/material.dart';
import 'package:uas/ui/login_page.dart'; // Pastikan import ini benar

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UAS Mobile',
      debugShowCheckedModeBanner: false, // Hilangkan pita 'Debug' di pojok kanan
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginPage(), // <-- Arahkan ke halaman login yang baru kita buat
    );
  }
}