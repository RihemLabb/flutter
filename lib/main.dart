import 'package:flutter/material.dart';
import 'package:crypto_app/screens/home_screen.dart';
import 'package:crypto_app/utils/responsive.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return MaterialApp(
          title: 'Crypto App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: const Color(0xFFF7931A),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFF7931A),
              primary: const Color(0xFFF7931A),
              secondary: const Color(0xFF627EEA),
            ),
            scaffoldBackgroundColor: const Color(0xFF0D0F26),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1A1F3F),
              elevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              iconTheme: IconThemeData(color: Colors.white),
            ),
            useMaterial3: true,
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}