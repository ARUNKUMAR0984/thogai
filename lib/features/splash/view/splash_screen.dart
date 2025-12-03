import 'package:flutter/material.dart';
import 'dart:async';
import '../../../core/utils/preference_helper.dart';
import '../../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), _checkNavigation);
  }

  void _checkNavigation() async {
    bool seenOnboarding = await PreferencesHelper.hasSeenOnboarding();
    bool hasUserInfo = await PreferencesHelper.hasUserInfo();

    if (!seenOnboarding) {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    } else if (!hasUserInfo) {
      Navigator.pushReplacementNamed(context, AppRoutes.userinfo);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child:Image.asset('assets/icons/App_Logo.png', width: 290, height: 290),
      ),
    );
  }
}
