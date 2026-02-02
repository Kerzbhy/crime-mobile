import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Jika pakai font
import 'screens/home.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Crime Zone Mobile',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.poppinsTextTheme(), // Biar font lebih modern
        useMaterial3: true,
      ),
      home: HomeScreen(), // Arahkan ke file home.dart
    );
  }
}