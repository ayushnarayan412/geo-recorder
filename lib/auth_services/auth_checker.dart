import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geo_recorder/pages/auth/sign_up_page.dart';
import 'package:geo_recorder/pages/home/home_page.dart';
import 'package:geo_recorder/pages/splash/splash_screen.dart';
import 'package:geo_recorder/permissions/permissions.dart';

class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {

  bool _startSplash = true;

  @override
  void initState() {
    super.initState();
    _startSplashScreen();
  }

  void _startSplashScreen() async {
    await Future.delayed(const Duration(seconds: 3));
    await AppPermissions.requestAll();
    setState(() {
      _startSplash = false;
    });
  }
  @override
  Widget build(BuildContext context) {
    if (_startSplash) {
      return const SplashScreen();
    }
    return StreamBuilder(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return const HomePage();
        } else {
          return const SignUpPage();
        }
      },
    );
  }
}