import 'package:flutter/material.dart';
import 'package:movieapp/pages/SplashScreen.dart';

void main() {
  runApp(const MovieApp());
}

class MovieApp extends StatefulWidget {
  const MovieApp({super.key});

  @override
  State<MovieApp> createState() => _MovieAppState();
}

class _MovieAppState extends State<MovieApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(primaryColor: const Color.fromARGB(66, 244, 67, 54)),
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
