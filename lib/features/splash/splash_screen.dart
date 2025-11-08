import 'package:flutter/material.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'dart:async';

import 'package:task_manager_project/features/auth/screens/sign_up.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showLogo = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 100), () {
      setState(() => _showLogo = true);
    });

    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SignUpScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.primary1,
      body: Center(
        child: AnimatedOpacity(
          opacity: _showLogo ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeIn,

          child: AnimatedSlide(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            offset: _showLogo ? const Offset(0, 0) : const Offset(0, 0.5),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              scale: _showLogo ? 1.0 : 0.7,

              child: Image.asset("assets/images/logo7.png", width: 300),
            ),
          ),
        ),
      ),
    );
  }
}
