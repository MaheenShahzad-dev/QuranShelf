import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran_app/Home.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
 
 

    return Scaffold(
      backgroundColor: Color(0xFF672CBC),
      body: Center(
        child: Image.asset(
          'assets/splash_logo.png',
          width: 200.w,
          height: 200.h,
            
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
